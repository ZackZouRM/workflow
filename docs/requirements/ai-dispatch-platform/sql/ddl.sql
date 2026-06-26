-- =====================================================================
-- AI 驱动发单/派单平台 · V1 核心表 DDL（精简版，2026-06-23）
-- 目标库：yanfa (MySQL 8)
-- 7→4 表精简（避免过度设计）：
--   · 争议 → 并入 dispatch_submission（1:1，争议是对某次交付验收结果的一次申诉+裁决）
--   · 验收逐条工具日志 → 去表，结果存 submission.verification_result(JSON)；工具级审计 YAGNI
--   · Agent 对话记录 → 去表，复用现有 platform_ai_conversation/msg，task 存 conversation_id 关联
-- 约定（对齐现有基类 com.yanfa.framework.bean.BaseModel）：
--   · 主键 id varchar(64) 雪花字符串(IdUtils.id())，应用注入，不自增
--   · 时间用毫秒 bigint：create_at/update_at（业务时间 deadline 等同）
--   · is_del int 软删；审计 create_by/create_name/update_by/update_name varchar
--   · 结构化字段用原生 json（domain 侧 String 存、手动 parse，不用 typeHandler）
--   · 关联"用户"的字段 bigint（user 表 bigint id）；关联本平台业务表的字段 varchar(64)
--   · credits 金额 decimal(12,6)，对齐 user.balance 精度；不碰 user 表结构
-- 全是新建 dispatch_ 前缀表，零碰现有任何表，可回滚(DROP 即净)。
-- =====================================================================

SET NAMES utf8mb4;

-- ----------------------------
-- 1) 任务主体
-- ----------------------------
DROP TABLE IF EXISTS `dispatch_task`;
CREATE TABLE `dispatch_task` (
  `id` varchar(64) NOT NULL COMMENT '主键，雪花字符串',
  `task_no` varchar(40) NOT NULL COMMENT '对外展示编号，如 T-20260623-001',
  `parent_task_id` varchar(64) NULL DEFAULT NULL COMMENT '追加单的父任务 id（复用本表）',
  `status` varchar(20) NOT NULL DEFAULT 'draft' COMMENT 'draft/published/in_progress/pending_review/completed/failed',
  `publisher_id` bigint NOT NULL COMMENT '发布者 user_id',
  `taker_id` bigint NULL DEFAULT NULL COMMENT '接单者 user_id',
  `conversation_id` varchar(64) NULL DEFAULT NULL COMMENT '关联现有 platform_ai_conversation（发布/接单对话，复用现有对话表）',
  `intake` json NULL COMMENT '原始输入 + 结构化需求',
  `acceptance_criteria` json NULL COMMENT '验收清单（每条含 auto_verifiable/verification_method）',
  `out_of_scope` json NULL COMMENT '明确不在本次范围内的事项',
  `pricing` json NULL COMMENT '定价明细（base/markup/suggested/final/cap）',
  `timeline` json NULL COMMENT '时间线（published/taken/deadline/ai_passed/auto_settle/completed，毫秒）',
  `task_post` json NULL COMMENT '任务帖（title/description/tags）',
  `deliverable_type` varchar(20) NULL DEFAULT NULL COMMENT '冗余：交付物类型 web_url/document 便于筛选',
  `final_price` decimal(12, 6) NULL DEFAULT NULL COMMENT '冗余：最终报酬(credits) 便于排序筛选',
  `deadline` bigint NULL DEFAULT NULL COMMENT '冗余：交付截止时间(毫秒) 便于定时任务扫描',
  `dispute_rounds` int NOT NULL DEFAULT 0 COMMENT '已发起争议轮次',
  `max_dispute_rounds` int NOT NULL DEFAULT 3 COMMENT '最多掰扯轮次',
  `is_del` int NOT NULL DEFAULT 0 COMMENT '是否删除 0否 1是',
  `create_by` varchar(64) NULL DEFAULT NULL COMMENT '创建人',
  `create_name` varchar(64) NULL DEFAULT NULL COMMENT '创建人名',
  `update_by` varchar(64) NULL DEFAULT NULL COMMENT '更新人',
  `update_name` varchar(64) NULL DEFAULT NULL COMMENT '更新人名',
  `create_at` bigint NULL DEFAULT NULL COMMENT '创建时间(毫秒)',
  `update_at` bigint NULL DEFAULT NULL COMMENT '更新时间(毫秒)',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_task_no`(`task_no` ASC) USING BTREE,
  INDEX `idx_publisher`(`publisher_id` ASC) USING BTREE,
  INDEX `idx_taker`(`taker_id` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE,
  INDEX `idx_parent`(`parent_task_id` ASC) USING BTREE,
  INDEX `idx_deadline`(`deadline` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '派单任务主体' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- 2) 交付物提交（每次提交一条；含验收结果 + 争议，三合一）
--    争议是对某次交付验收结果的一次申诉+裁决（1:1），故并入此表而非单建争议表。
-- ----------------------------
DROP TABLE IF EXISTS `dispatch_submission`;
CREATE TABLE `dispatch_submission` (
  `id` varchar(64) NOT NULL COMMENT '主键，雪花字符串',
  `submission_no` varchar(40) NOT NULL COMMENT '业务编号',
  `task_id` varchar(64) NOT NULL COMMENT '关联 dispatch_task.id',
  `taker_id` bigint NOT NULL COMMENT '接单者 user_id',
  `round` int NOT NULL DEFAULT 1 COMMENT '第几次提交',
  `deliverable` json NULL COMMENT '交付物（type/content/file_hash）',
  `verification_result` json NULL COMMENT '验收结果（overall/逐条 checklist+证据/report_url/verified_at；含工具执行细节）',
  `overall_result` varchar(20) NULL DEFAULT NULL COMMENT '冗余：pass/fail/pending_human',
  `submitted_at` bigint NULL DEFAULT NULL COMMENT '提交时间(毫秒)',
  -- 争议（此次交付被异议时填；1:1 并入）
  `dispute_complaint` text NULL COMMENT '发布者争议投诉内容',
  `dispute_judgment` json NULL COMMENT '判官判定（type/reasoning/action + 引用的 AC 条目）',
  `judgment_type` varchar(30) NULL DEFAULT NULL COMMENT '冗余：requirement_change/unmet_requirement/minor_clarification',
  `dispute_resolved_at` bigint NULL DEFAULT NULL COMMENT '争议解决时间(毫秒)',
  `is_del` int NOT NULL DEFAULT 0 COMMENT '是否删除 0否 1是',
  `create_by` varchar(64) NULL DEFAULT NULL COMMENT '创建人',
  `create_name` varchar(64) NULL DEFAULT NULL COMMENT '创建人名',
  `update_by` varchar(64) NULL DEFAULT NULL COMMENT '更新人',
  `update_name` varchar(64) NULL DEFAULT NULL COMMENT '更新人名',
  `create_at` bigint NULL DEFAULT NULL COMMENT '创建时间(毫秒)',
  `update_at` bigint NULL DEFAULT NULL COMMENT '更新时间(毫秒)',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_submission_no`(`submission_no` ASC) USING BTREE,
  INDEX `idx_task`(`task_id` ASC) USING BTREE,
  INDEX `idx_taker`(`taker_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '派单交付物提交（含验收结果+争议）' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- 3) credits 冻结账户：本金在 user.balance（充值余额），此表只记 dispatch 维度冻结额；
--    不碰 user.block_amount（不复用 AI 计费冻结）。一个用户一行。
-- ----------------------------
DROP TABLE IF EXISTS `dispatch_account`;
CREATE TABLE `dispatch_account` (
  `user_id` bigint NOT NULL COMMENT '用户 user_id（关联 user 表）',
  `frozen` decimal(12, 6) NOT NULL DEFAULT 0.000000 COMMENT 'dispatch 维度冻结的充值 credits（可用 = user.balance - frozen）',
  `create_at` bigint NULL DEFAULT NULL COMMENT '创建时间(毫秒)',
  `update_at` bigint NULL DEFAULT NULL COMMENT '更新时间(毫秒)',
  PRIMARY KEY (`user_id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '派单 credits 冻结账户' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- 4) credits 流水（冻结/划转/退款；仅充值 credits，dispatch 自管托管，不复用 user.block_amount）
--    idempotency_key 唯一，保证幂等（防重复扣/漏退）。
-- ----------------------------
DROP TABLE IF EXISTS `dispatch_credits_ledger`;
CREATE TABLE `dispatch_credits_ledger` (
  `id` varchar(64) NOT NULL COMMENT '主键，雪花字符串',
  `ledger_no` varchar(40) NOT NULL COMMENT '业务编号',
  `user_id` bigint NOT NULL COMMENT '账户 user_id',
  `task_id` varchar(64) NULL DEFAULT NULL COMMENT '关联任务 id',
  `tx_type` varchar(20) NOT NULL COMMENT 'freeze/unfreeze/transfer/refund/lock/settle',
  `amount` decimal(12, 6) NOT NULL COMMENT '变动 credits（正值，对齐 user.balance 精度）',
  `direction` tinyint NOT NULL COMMENT '1 收入 / -1 支出',
  `status` varchar(20) NOT NULL DEFAULT 'pending' COMMENT 'pending/success/failed',
  `idempotency_key` varchar(64) NOT NULL COMMENT '幂等键，防重复扣/漏退',
  `remark` varchar(255) NULL DEFAULT NULL COMMENT '备注',
  `create_at` bigint NULL DEFAULT NULL COMMENT '创建时间(毫秒)',
  `update_at` bigint NULL DEFAULT NULL COMMENT '更新时间(毫秒)',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_ledger_no`(`ledger_no` ASC) USING BTREE,
  UNIQUE INDEX `uk_idempotency`(`idempotency_key` ASC) USING BTREE,
  INDEX `idx_user`(`user_id` ASC) USING BTREE,
  INDEX `idx_task`(`task_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '派单 credits 流水账' ROW_FORMAT = DYNAMIC;
