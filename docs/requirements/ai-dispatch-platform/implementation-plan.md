# V1 执行方案（落地版 · 硬门 2 产物）

> 这是动代码前的**执行锚**：写清 dispatch 怎么落进 yanfa-ai-api、对接哪些现有类、每层怎么写，以及**需要你拍板的执行细节**（标 ⚠️，集中在 §7 一次过）。对齐后照此写代码、不再逐步打断。活文档，边写边更新。
> 说明：下面"✅ 已查证"=读真实代码确认的；"🔍 写代码时核实"=探查里偏建议、需对照现有代码再敲定的，不当定论。

---

## 1. 模块落点（骨架已建）

- 后端：`yanfa-platform-dispatch`（已建 pom：`platform-dispatch-service` + `platform-dispatch-api` 双子模块，已注册进父 pom）。包名 `com.yanfa.platform.dispatch.*`，路由前缀 `/dispatch-api/...`。
- 前端：独立新仓 `dispatch-web`（D8），搬 glb_site 的请求层/登录/shadcn。
- 表：6 张，DDL 已出（`sql/ddl.sql`）。

## 2. 复用的现有能力（对接清单）

| 能力 | 现有类 / 方法 | 怎么用 | 状态 |
|---|---|---|---|
| 当前登录用户 | `UserTokenHolder.getRequiredUserId()` → Long | Controller 里直接取；全量 JWT 拦截器已挂 | ✅ 已查证（注意 `UserToken.userId` 底层是 String） |
| 交付物存储 | `S3Utils.uploadPrivate(dir, file)` / `getPresignedUrl(key, sec)` | 交付物走**私有 bucket** + 预签名 URL（不可公开直链） | ✅ |
| 定时任务 | `@Scheduled(cron=...)` + `SchedulingConfig`（线程池 10） | 48h 结算 / 截止检查 | ✅ |
| 异步验收 | `FailedQueueRetryScheduler` + 失败队列那套 | 验收异步执行 + 失败重试（指数退避） | ✅ |
| 业务异常 / ID | `ServiceException` / 雪花 ID | 抛业务异常；主键 `@TableId(type=INPUT)` 应用注入 | 🔍 ID 生成器确切类名写时核实 |
| 统一返回包装 | controller 返回包装类 | 照现有 controller 用 | 🔍 确切类名（`BaseResponse`? `R<T>`?）写时对照一个真实 controller 敲定 |

## 3. 三个 Agent 的落地

**发布 Agent / 判官 Agent —— 配置式，几乎零代码** ✅
- 现有 `platform_ai_agent` 表插一条记录即可（`agent_source` 决定走 Dify / OpenAI 实现，prompt 入库）。Java 侧调 `AgentAPI.chatStream()` 走 SSE 流式（事件 `agent_message`/`message_file`/`message_end`）。
- 判官要"锚定 AC"：靠 prompt 工程 + **后处理 JSON 校验**（框架无强制 schema，见下）。

**验收 Agent —— V1 唯一硬骨头，必须 Java 层自写** ✅（已查证现有框架不支持）
- 现有框架**无** function calling / 工具自主调用 / 强制 JSON schema。所以在 dispatch 写一个 `AcceptanceAgentCall`，自己实现 **ReAct 循环**：LLM 决策 → 调白名单工具 → 结果回灌 → 循环 → 出结构化报告。三道护栏全在这层加：
  - 护栏① 工具白名单+配额：dispatch 建工具注册表（`fetch_url`/`screenshot`/`parse_doc`/`vision_check`/`semantic_match`/`hash_check`），循环外套调用次数/成本上限、超限熔断标"验收异常"。
  - 护栏② 强制结构化证据：prompt 强制 JSON + 代码 schema 校验，不合格重试。
  - 护栏③ 锚定 AC：每条结论带 `ac_id`，代码校验落在该任务 AC 集合内。
- Vision/OCR：复用现有 `files` 入参 + GPT-4o/Gemini vision；OCR 现有 `OCRUtils`。

**Agent 消耗计费（2026-06-18 补，与任务托管 credits 分开）**：用发布/验收 Agent 产生的 AI 模型/工具成本，作为**平台新增 agent** 走现有计费——注册 `platform_ai_agent` + `AbstractLifeCycleService.before/after` 扣费 + `bill` 记账，从用户 AI 余额/订阅扣。**这与任务托管 credits（`user.balance` 报酬，dispatch 自管）是两套钱、不混**。

## 4. 数据层落地

- 6 张表按现有四层模板写：domain（`@TableName`/`@TableId(type=INPUT)`/Lombok）、Mapper（`extends BaseMapper<T>` + XML）、Service（`IService` 接口 + `Impl`）、Controller（`/dispatch-api/...` + `@Valid`）。
- **JSON 字段（已定）**：跟现有一致——domain 里对应字段用 `String` 存原始 JSON、业务层手动 parse（现有项目不用 typeHandler）；另用 `@TableField(exist=false)` 的对象字段承载反序列化结果。DDL 的 `json` 列类型兼容（可当字符串读写）。

## 5. credits 落地（已定 2026-06-18：同一种代币、仅充值参与、dispatch 自管托管，**不复用现有冻结**）

产品定调三点：
- **不发明第二种代币**：credits 就用现有 `user.balance`（它本身是**充值余额**；订阅额度在 `subscription_plan`，不在 balance）。
- **仅充值 credits 参与**：只有 `user.balance`（充值）能发/接任务；订阅、免费额度不参与。
- **不复用现有冻结逻辑（深层原因＝可回滚性）**：本项目有相当概率回滚，**绝不深度耦合现有代码**。dispatch 对 `user.balance` 的读和写**全用自己的 mapper/SQL、零调用现有 `UserService`/`UserMapper`**——dispatch 是挂在 user.balance 上的独立模块，回滚＝整个拔掉、靠 `dispatch_credits_ledger` 追溯修正余额，不碰现有 AI 计费。不碰 `user.block_amount`，自建 `dispatch_account.frozen`。

落地：
- 新增 `dispatch_account(user_id, frozen)` 记 dispatch 维度冻结额；可用 = `user.balance − dispatch_account.frozen`。
- 资金流（dispatch 自己的 mapper 操作 `user.balance` + 自己的 `frozen`，全程 `@Transactional` + 幂等键写 `dispatch_credits_ledger`）：
  1. 发布冻结：校验 `balance − frozen >= price` → `frozen += price`（钱不动，仅标记锁定）。
  2. 预检过划 50%：发布者 `balance −= 50%`、`frozen −= 50%`；接单者 `balance += 50%`。
  3. 确认/超时划剩 50%：同上划余下。
  4. 失败退还：`frozen −= price`（解冻），balance 不动。
- **风险（盯死）**：dispatch 直接改共享 `user.balance` → 必须乐观锁（`where balance - ? >= ?` / `where balance >= ?`）防并发；**给接单者加余额现有没有**（`updateBalance` 只减）→ dispatch 自己写 `balance = balance + amount`。
- 写代码时核实：`user.balance` 确为充值余额（现有扣费优先级 subscription_plan 先于 user.balance）。金额精度 `decimal(12,6)`。

## 6. 部署落点（已定：挂现有 AiApplication）

- 现在只有一个 platform 级应用 `AiApplication`（`scanBasePackages="com.yanfa"`，Dockerfile-ai-api，:8070）。V1 把 dispatch 挂进它：`platform-ai-app` 的 pom 加 `platform-dispatch-api` 依赖，dispatch 的 controller/service/dao 靠 `com.yanfa` 全包扫描自动注册进 ai-api.jar，**无需新建 app/启动类/Dockerfile**。
- 写代码时核实：现有 `@MapperScan` 是否已覆盖 `com.yanfa.**.dao` / `mapper`（覆盖到 dispatch 的 dao 包）。
- 日后 dispatch 要独立扩展，再平滑拆 `dispatch-app` + 独立 Dockerfile（纯配置变更、不改 Java）。

---

## 7. 执行细节决策（已敲定）

1. **验收 Agent**：✅ **A — Java 自实现 ReAct + 护栏**（用户 2026-06-18 拍板）。V1 主要工作量。
2. **credits 账户**：✅ 复用 AI 侧 `user.balance/blockAmount` 三阶段托管 + `dispatch_credits_ledger` 流水（见 §5）。
3. **JSON 字段**：✅ String 手动 parse，跟现有一致（见 §4）。
4. **发布/判官 Agent 底层**：✅ `agent_source='dify'`（现有 ~95% 走 Dify、DifyAgentCall 成熟）；验收 Agent 用自定义 source + 自写 `AcceptanceAgentCall`。
5. **dispatch 部署**：✅ 挂现有 `AiApplication`（见 §6），不新建 app/Dockerfile。

仅剩"写代码时核实"项（不阻塞编码，写到对应层时对照真实代码敲定）：统一返回包装类确切类名、ID 生成器类名、`@MapperScan` 是否覆盖 dispatch dao 包、domain 是否继承统一 `BaseModel` 基类。

---

## 8. 对齐后下一步

过完 §7，按 tasks.md「阶段 1 发布闭环」开写：发布 Agent 配置 + 发布对话页 + task 落库 + credits 冻结。
