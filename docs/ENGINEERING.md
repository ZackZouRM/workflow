# OMS Engineering Rules

This file collects durable engineering rules for OMS-related work. Requirement-specific choices still belong in that requirement's folder.

## Repository Use

Use the main repositories by default:

- `glb_admin`
- `glb_site`
- `yanfa-oms`
- `yanfa-feature-api`
- `yanfa-ai-api`

Do not duplicate these repositories for a new requirement unless the user explicitly asks for an isolated parallel workspace.

## Data First

For feature work, define the data shape before implementing business logic. This includes database tables, JSON payloads, public responses, AI operation plans, and frontend state.

If the data structure is unclear, write the uncertainty into the requirement spec and ask before coding.

## Permissions

Protected admin work must include a permission matrix.

Check all layers:

- Backend guards such as `@PreAuthorize`.
- Page menu records in `sys_menu`.
- Button/action permission records in `sys_menu`, normally `menu_type = 'F'`.
- Frontend button visibility or disabled states when supported.
- Role binding impact in `sys_role_menu`.

Creating permission nodes and binding them to a role are separate shared-environment changes. Role bindings require explicit confirmation.

## System Base Data

Do not silently create or repair mature-system base data such as parent menus, roles, users, dictionaries, tenants, or existing config records.

When a feature attaches to existing base data, query the exact record first. If it is missing, duplicated, renamed, or structurally different, stop and explain the finding.

## Database Changes

SQL must state its target purpose and environment assumptions. For shared environments, provide rollback SQL when practical.

Separate durable feature data from runtime usage data. The full durable-vs-runtime list and the production-SQL assembly checklist live in `Production SQL Handoff` below; the system base-data policy lives in `docs/CLOUD.md` ("System Data Policy").

## Logging

For RuoYi/Spring Boot services, keep logging compatible with Spring Boot's bootstrap path.

- Prefer `logback-spring.xml` under module resources.
- Avoid duplicate Logback config files.
- Avoid direct `JoranConfigurator` or `LoggerContext` initialization unless the existing project already uses it.
- After logging changes, verify packaged startup logs and confirm useful application logs are visible.

Keep runtime logs clear and low-volume — logs should help identify the request, state, failure, and duration, not turn normal traffic into an IO load problem or a secret-leak surface.

- Use `INFO` for bounded lifecycle events: startup, config summary without secrets, one operation summary, important state transitions, and failures needing operator attention.
- Use `DEBUG` for detailed diagnostics: provider payload snippets, retry decisions, polling details, per-item batch progress, and parsed intermediate structures.
- Avoid log lines inside tight loops, provider polling loops, scheduled scans, or per-row batch operations unless they are debug-gated, sampled, or summarized.
- Never log base64, binary/media content, full generated text, full third-party responses, large JSON payloads, access tokens, API keys, cookies, authorization headers, database credentials, or personal data.
- When wrapping an external tool or SDK, capture detailed output only on failure and truncate it to a readable size.
- Prefer one concise success/failure line with stable context (request ID, task ID, model ID, path, status, duration, short error reason) over multi-line dumps.
- Before release, scan the diff for temporary logging: `System.out`, `printStackTrace`, broad payload dumps at `INFO`, debug traces left un-demoted, and repeated logs in hot paths.

## Runtime Configuration

Environment-specific values belong in profiles, environment variables, deployment templates, or secret injection, not hard-coded code.

Before release, check:

- Code reads the variable.
- Deployment exposes the variable.
- Runtime is using the intended profile, endpoint, and database.

Test and production values must be reviewed separately.

## Environment Switching And Temporary Verification

The rules for confirming the active route — record the frontend URL, the API base URL actually used, the backend service/branch/profile, and the database environment before judging behavior, and never infer the environment from a page URL alone — are defined in `docs/CLOUD.md` ("Frontend API Routing Checks" and "Browser Regression Checks") and `AGENTS.md` ("Local And Shared Service Routing"). Follow those when switching environments. This section only adds what is specific to temporary verification shortcuts and scheduled jobs.

Temporary verification shortcuts must be named and cleaned:

- Local-only login bypasses, forced user IDs, `devUserId` query paths, mock fallbacks, temporary balances, one-off test rows, debug logs, and localhost API overrides are allowed only for local verification unless explicitly approved for a shared environment.
- Shared test data mutations require confirmation and should be recorded with cleanup or rollback notes.
- Before pushing or release handoff, search the actual diff for temporary auth, mock fallback, local domains, test accounts, hard-coded IDs, debug output, and environment-specific values.
- If a provider key or live integration is configured, failures should be visible in shared environments unless the product requirement explicitly calls for a fallback. Silent fallback to mock data can hide broken test or production configuration.

For scheduled jobs, queues, and batch processors, verify more than "the job exists":

- Check the runtime profile enables the job.
- Check the batch size, ordering, cursor, and retry behavior cannot let old not-ready records block later ready records.
- Check at least one positive case, one not-ready case, and one failure/retry case when feasible.
- Record the log line or database evidence proving the scheduled path ran in the intended environment.

## AI Features

AI may infer intent, suggest names, draft plans, and explain changes. Application code must validate final operations before writing shared data.

For large pasted materials, prefer deterministic extraction and backend expansion over forcing the model to output every row. Large input size is a technical processing concern, not a business intent signal.

### System Prompt Language — Always English

Every system prompt **we** author for an agent must be written in English. This covers system prompts, tool descriptions, tool parameter descriptions, skill files, and any other instruction text the model reads but the end user never sees.

This is **not** about user-facing text. Product copy, error messages, briefing bodies, and anything rendered in the UI follow the normal i18n rules (all locales completed in the same change). The boundary is the reader: model reads it → English; human reads it → i18n.

Why:

- Instruction-following and tool-calling are measurably more reliable in English across the models we use. Non-English instruction text degrades exactly the behaviours that have no fallback — whether the model calls the submit tool at all, whether it respects an output contract.
- Mixed-language prompts are worse than either pure language: the model starts mirroring the prompt's language in its output, which silently breaks downstream parsers that expect a fixed shape.

**Translating an existing prompt is a behavioural change, not a text change.** A literal translation moves tokens around and can break a contract the original prompt happened to hold together. Real case (2026-09-14, AI RSS `ph-airss-english260914`): after the prompts were translated to English the model started writing the document into the message body instead of calling the submit tool, and started emitting the title ahead of the front-matter so every downstream keyword read came back empty. Both needed follow-up fixes on the same day.

How to apply:

- New prompt → write it in English from the start. Do not draft in Chinese and translate.
- Translating an existing prompt → re-run the contract checks that prompt is responsible for (does it still call the required tool, is the output shape still parseable), not just a read-through. Treat it as a code change with a verification step, per Verification below.
- Decision rationale, trade-offs, and incident history go in **code comments**, not in the prompt, and those comments stay in the repo's normal language.

## Verification

Run checks that match the risk:

- Compile/build for backend and frontend code.
- Browser verification for user-facing or admin UI.
- API smoke tests for changed endpoints.
- Database queries for menu, permission, config, or migration changes.
- Runtime/deployment log checks for profile, Docker, logging, or provider changes.

Report what was verified, what was not verified, and what risk remains.

## Release Hygiene

Before pushing or handing off:

- Fetch and incorporate the target remote branch when pushing shared branches.
- Check each affected repository's status, and compare it against its target branch — a clean worktree only proves no local edits, not that the target already has the requirement.
- When the release source is a broader branch than the target, cherry-pick or copy only the intended requirement's commits/files; do not merge the whole source branch when it carries unrelated work.
- Review the actual diff (staged and unstaged separately) for secrets, local URLs, test data, debug code, and environment switches.
- Confirm static frontend bundles deployed to the target environment include the new route/page.
- Include SQL, permission matrix, runtime variables, rollback notes, and manual steps in `release.md`. For multi-repository releases, include the repository release matrix (see `AGENTS.md` § Git And Remote Branch Boundary).
- For production releases, include the database/durable-data handoff by default, or an explicit "no database change required" note — see `Production SQL Handoff` below.

## Production SQL Handoff

Production SQL must be assembled from durable feature requirements, not copied blindly from test data. The durable-vs-runtime distinction itself is defined once in `docs/CLOUD.md` ("System Data Policy"); this section is the executable checklist for assembling production SQL.

Before preparing production SQL:

- Compare the expected production schema/base data with the test assumptions.
- List every durable item needed by the feature: schema, menu/action permissions, model/robot/agent registry rows, system prompts, config rows, scheduled-job config, and seed data.
- Exclude runtime usage data: test users, balances, request records, logs, invite attempts, temporary predictions, debug rows, and one-off fixes.
- Query production before adding compatibility DDL such as an optional `ALTER TABLE`. If production already has the target structure, move that DDL to an optional note instead of executing it as part of the main script.
- Include verification queries that prove the inserted or updated records are present and internally consistent.
- Include rollback SQL where practical, or explicitly explain why rollback must be manual.
- A missing or disabled durable registry row (e.g. an agent/model/robot table row a feature validates against) can make a freshly deployed feature look broken even though the code is correct — the handoff must either include that row or explicitly state the feature stays unavailable until operations applies it.

When IDs differ by environment, do not rely on a test ID as a universal constant. Resolve the target record by stable keys where possible, or document the exact production ID source and verification query.

## Agent Product Judgment（2026-09-18 从 CLAUDE.md 铁律10/11 移入）

这两条是**产品判断，不是每轮行为规则**——它们没有触发时机也没有宾语，放在每轮常驻的 CLAUDE.md 里只会稀释可执行条款的密度，故移到这里，做设计/技术选型时读。

- **评估集合优先于功能数量**：决定 agent 项目成败的根本因素，是建立评估集合和能反馈真实使用场景的测试案例。功能做得多但没有评估集，等于没有方向盘。
- **工程化与 AI 原生能力的边界**：哪些需要工程化实现、哪些交给 AI 原生能力，这个度决定产品成败。默认怀疑"再加一层编排/流程/状态机"的冲动——先问这件事模型自己能不能做好。
