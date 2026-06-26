# AI 驱动发单/派单平台 · V1 任务拆解

## 状态

进入开发。代码在 `workflow/yanfa-ai-api` 的 `feature/dispatch-v1` 分支（**projecty 已废弃删除**）。文档齐：spec / design / design-preview / architecture / implementation-plan。阶段 1 后端任务基础层已写完并 **mvn 编译通过**（已确认：Reactor 含 platform-dispatch-service[4 源文件] + api[2 源文件]，BUILD SUCCESS）。

## 阶段 0 · 地基

- [x] 代码仓：projecty 废弃删除，改用 `workflow/yanfa-ai-api`，开发分支 `feature/dispatch-v1`
- [x] `dispatch` 模块骨架：父 pom 注册 + service/api 双子模块 pom，**mvn 编译通过**
- [x] 前端仓 `dispatch-web`（`dispatch-dev/dispatch-web`）：Next15+React19+tailwind 项目，复用 glb_site 设计 token，**dev 端口 3456 跑起来 HTTP 200**（579 modules）
- [x] 核心表 DDL：6 张表，已按 `BaseModel` 重写（id varchar 雪花 / create_at-update_at 毫秒 / credits decimal），见 sql/ddl.sql
- [ ] 打通新前端与现有 JWT 用户体系（不让用户重新注册）

## 阶段 1 · 发布闭环

- [x] 任务基础层（后端）：`DispatchTask` domain + `DispatchTaskMapper` + Service（createDraft/getById/listByPublisher/updateDraft）+ Controller（/dispatch-api/task: draft/detail/mine）+ `DispatchResponse`，编译通过
- [x] credits 托管服务（后端）：`dispatch_account` + `dispatch_credits_ledger` + 独立 `DispatchUserBalanceMapper`（自己操作 user.balance，零耦合现有 UserService）+ `DispatchCreditService`（freeze/transfer/refund/getAvailable，事务+幂等+乐观锁+留痕），编译通过（service 11 源文件 SUCCESS）
- [ ] 发布 Agent prompt（一段对话产出：结构化需求 + 验收清单 + 推荐价 + 任务帖）
- [ ] 推荐价规则（按交付物类型/验收条目数/deadline 算区间）+ AI 解释
- [x] 发布对话页 P03 静态 UI：dev 渲染验证通过（HTTP 200，左对话流 + 右实时预览，全英文 + glb_site 视觉）
- [ ] P03 接后端：SSE 流式对话 + 发布接口（把静态 UI 接到 dispatch 后端）
- [x] 发布接口（后端）：草稿→发布（校验 → 先 `freeze` 冻结报酬 → 置 published，一个事务），POST /dispatch-api/task/{id}/publish，**编译通过**（独立工作区 dispatch-dev/，MVN_EXIT=0 BUILD SUCCESS）
- [x] 工作区隔离：dispatch 独立 clone 到 `dispatch-dev/yanfa-ai-api`（feature/dispatch-v1，已 commit），隔离 appmod 自动切分支

## 阶段 2 · 接单与交付

- [x] 接单（后端）：`accept` 防并发抢单（published→in_progress）+ 广场 `listPublished` + 我接的 `listByTaker`，编译通过
- [x] 提交交付物（后端）：`DispatchSubmission` 全链路（submit 写 submission/round 递增 + task→pending_review，listByTask），POST /dispatch-api/submission
- [ ] 任务广场 P01 + 任务详情 P02（前端）
- [ ] deadline 倒计时（定时任务监控）
- [ ] 交付物文件上传 S3 + HashChecker 防重复提交（接 submit 之前）

## 阶段 3 · 验收（核心难点，重点投入）

- [ ] 验收预检 Agent 编排
- [ ] 预检工具：网页（200/含要素/截图）、文档PPT（可打开/页数字数/关键词/转图）、语义相关性（防白嫖）
- [ ] 验收报告页 P07（逐条 AC 结果 + 证据 + 整体结论）
- [ ] 预检通过 → 自动划 50%（锁定到结算）

## 阶段 4 · 结算与争议

- [ ] 48h 自动结算 + 截止检查（定时任务）
- [ ] 发布者确认 / 48h 超时 → 划剩余 50%；失败 → 全额退还
- [ ] 争议判官 Agent（判定引用 AC 条目）+ 争议页 P08
- [ ] 追加单 = 带 parent_task_id 的新任务（复用发布流程）

## 阶段 5 · 评估（铁律11，贯穿，不可省）

- [ ] 建评估集：真实「任务规格 + 合格/不合格交付样本」（先网页、再文档）
- [ ] 测发布对话轮次（目标 <5）、预检覆盖率与准确率（愿景 ≥70%）、争议率
- [ ] 跑真实用户小范围测试，收集需求侧敞口数据（是否有人愿意发/接）

## 验证 / 备注

- 待产品侧决策项见 spec §7（不阻塞开发，先用默认值）。
