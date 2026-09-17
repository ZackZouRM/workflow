# OMS Workflow

This file defines how new requirements are started, discussed, implemented, verified, and released inside the OMS workspace.

## Core Rule

Global rules live at the OMS root. Requirement details live under one requirement folder. Code repositories are shared by default.

```text
OMS/
  AGENTS.md
  docs/
    CLOUD.md
    WORKFLOW.md
    DESIGN.md
    ENGINEERING.md
    ARCHITECTURE.md
    ROADMAP.md
    templates/
    requirements/<requirement-slug>/
  glb_admin/
  glb_site/
  yanfa-oms/
  yanfa-feature-api/
  yanfa-ai-api/
```

Do not create a new copy of a code repository for every requirement. Use the main repositories unless the user explicitly asks for parallel isolated work.

## Requirement Folder

Every meaningful requirement gets its own folder:

```text
docs/requirements/<requirement-slug>/
  spec.md
  design.md
  design-preview.html
  architecture.md
  tasks.md
  changelog.md
  test-notes.md
  release.md
  sql/
```

This is the **full set of possible artifacts, not a mandatory checklist**. Produce each one only when it is actually needed (see Stages → On-Demand Artifacts); a small change may produce none. Order is not fixed.

The slug should be short, lowercase, and stable, such as `navigation-management` or `features-page-factory`. If the user gives only a Chinese name, choose a clear English slug and keep the Chinese name in `spec.md`.

## 需求主文件 `spec.md` —— 唯一容器（2026-09-18 定，对应 CLAUDE.md 铁律10）

**为什么要有这一节**：2026-09-17 glb_site 提生产分支漏掉需求，根因是 **git 里没有任何一个对象代表"这个需求的全部改动"**——同一需求先后开了三条分支（两条挂测试线、一条挂生产线），内容散落，提生产时只能凭记忆拼，而记忆被上下文压缩蒸发过。用户的判断是对的：**文档和工程范围必须收在同一个容器里，需求才不会漏。**

### 三条硬性约定

1. **一个需求一个文件夹，文件夹里一份 `spec.md`。** 它在需求讨论过程中**自动产生**（不用用户开口要），我**自动更新**。
2. **反复改写，不累积。** 过程中产生的讨论记录、被否掉的方案、阶段结论 → 一律进 `changelog.md` 当**日志**（可过期、只读）。`spec.md` 永远只描述**现行答案**。判据同铁律6★：「仓里现在对这件事有几个答案」，数出来 >1 就当轮改掉过期那份。
3. **开工 / 提测 / 提生产前先重读它**，不许凭记忆——压缩会蒸发记忆，磁盘不会。

### `spec.md` 必含的两块（缺一块就不算 spec）

**① 需求怎么产生的** —— 背景、要解决谁的什么问题、**用户拍板过的决定逐条记名**（含被否掉的方案和否掉的理由）。作用：换一轮上下文之后，"我们为什么这么做"还在。

**② 覆盖范围** —— 两个子项，都是给机器读的：

- **改动清单**：本需求要做的事逐条列，每条后面挂 **commit SHA**（未做的写 `待做`，做不了的写 `不做 + 原因`）。提生产时逐条点名就有据可依，不靠回忆。
- **路径范围声明**：一行 glob，声明这个需求**允许改哪些路径**。

```yaml
# spec.md 头部的机读块，验收脚本直接读它
scope:
  repo: glb_site
  branch: 20260917_zack_ai_rss          # 一条，全程只更新它
  baseline: origin/new_master           # 生产基线
  paths:
    - "app/[lang]/ai-rss/**"
    - "components/ai-rss-entry/**"
    - "app/i18n/locales/*.json"
```

**路径范围声明是"不问就扩大范围"这一类事故的唯一机器闸门**：改到声明之外的文件 → `scripts/验收.sh` 当场标红 → 必须先停下来问用户。2026-09-17 "做 AI RSS 需求却改了全站配色"如果当时有这一行，会在提交时就红。

⚠️ **写 `paths` 的坑**：git pathspec 里 `[lang]` 会被当成**字符类**（匹配 l/a/n/g 单字符），`app/[lang]/ai-rss/*` 恒匹配 0 个文件。必须用 `:(literal)` 前缀或在脚本里走 `--literal-pathspecs`。这个坑 2026-09-18 真实造成过一次"diff 为空 ⇒ 已对齐"的误报。

## Requirement Size

Size is only a rough hint for **how many artifacts will likely get triggered** (see Stages), not a fixed required set. Bigger work trips more triggers.

- S: small bug / copy / config change. Usually cleared by conversation alone — often zero documents. No execution plan needed when there is no integration complexity (a one-line fix, a copy tweak).
- M: ordinary feature or page. Usually triggers an execution plan (Gate 2); `design.md` + `design-preview.html` if there is a clear primary visual page; `release.md` when it ships.
- L: cross-repository / database / permission / AI / billing / deployment / production-risk work. Most artifacts get triggered (`architecture.md`, execution plan, `sql/`, `release.md` …) — produce them as triggered, not to fill a checklist.

## Stages — Three Hard Gates + On-Demand Artifacts

Don't treat the flow as a waterfall of ordered, document-per-step gates. Treat it as **three hard gates that must always be cleared (irreversible / affects others) + a set of artifacts produced on demand (written to be *read*, not to complete a process).**

### Hard Gate 1 · Intent alignment (before starting)

Align on the business goal and expected behavior. This can be a short conversation — a `spec.md` is not mandatory here. Write `spec.md` when scope is fuzzy, must survive across sessions, or will be handed off.

### Hard Gate 2 · Execution plan (before touching real code that has integration complexity)

Before writing real code that touches several existing classes/APIs, a new module, data structures, or crosses layers, there must be an **execution plan** that lands on concrete, executable detail:

- which existing classes / APIs / tables it reuses or modifies, and how;
- what is added vs changed; how data maps;
- **an explicit list of the execution details that need the user's sign-off.**

This plan is the agent's **anchor** (prevents drift / "not building what we agreed") and the user's **interface** to understand and supervise. Batch the detail confirmations here; once aligned, code straight to the plan without step-by-step interruptions. It is a living doc — update it while reading the code. Put it in `architecture.md` or a dedicated `implementation-plan.md`.

A one-line fix / copy tweak with no integration complexity does not need this — Gate 1 conversation is enough.

### Hard Gate 3 · Release (before pushing remote / changing a shared environment)

There must be `release.md` (SQL, permission matrix, rollback, runtime variables) + explicit user confirmation. The shared-environment-change boundary is never relaxed.

For multi-repository releases, `release.md` must include a repository matrix (repository, target branch, source branch/commit, intended changes vs. target, pushed?, deployed?, remaining manual steps — see `docs/templates/release-note.md`). Do not mark a repository as "not needed" based only on a clean worktree; compare it against the target branch.

When a requirement has been validated against a test database and is moving to production, prepare the test-to-production data handoff by default — required even without an explicit ask. If no production database change is needed, write that conclusion down with its verification basis instead of leaving the section empty.

### On-Demand Artifacts (produce only when the reason holds; order not fixed)

| Artifact | Produce it only when… |
|---|---|
| `spec.md` | scope must be pinned / survive across sessions / be handed off |
| `design.md` + `design-preview.html` | user needs to confirm product shape / visuals (preview only for a clear primary visual page) |
| `architecture.md` | cross-repository / touches DB / touches permissions (high cost of error) |
| `tasks.md` | work is too big to hold in one context and needs step tracking |
| `changelog.md` | a material requirement change happens mid-implementation and needs a record |
| `test-notes.md` | a shared environment changed / shipping — verification must be recorded |
| `release.md` + `sql/` | pushing remote / shipping (this is Gate 3's output) |
| (none hold) | small change → just do it + one-line sync, zero documents |

**Core judgment: a document's value is in being *read* (by the user, the next agent, collaborators), not in being *produced*. Write it for a reader → keep it; write it to complete a checklist → skip it.** Order is not fixed — design-preview can come before spec; the execution plan can be filled in while reading code.

### Converge confirmations, don't drip them

Collect the details that need user sign-off and batch them at Gate 1/2; once aligned, push through to the next hard gate without step-by-step confirmation (see CLAUDE.md 铁律12).

## Role Views

The agent should use these views as internal checks, not as separate heavyweight personas:

- Requirement analyst: clarify intent, scope, acceptance criteria, and pending questions.
- Product/design reviewer: make the workflow understandable and usable for operators or visitors.
- Architect: identify repository, API, database, permission, runtime, and deployment impact.
- Developer: implement focused tasks in the existing code style.
- QA: verify against acceptance criteria and record remaining risk.
- SRE/environment reviewer: required when deployment, logs, runtime config, Docker, database, Redis, or provider keys are involved.
- Security reviewer: triggered by login, permissions, payment, balances, secrets, personal data, or public APIs.

## Parallel Workspaces

Parallel code work is opt-in. Only create a separate workspace when the user asks for parallel development, isolation from main local debugging, or a safe long-running branch.

Recommended location:

```text
workspaces/<requirement-slug>/
```

Archived old workspaces live under:

```text
archive/workspaces/
```

Archive should keep only working files such as specs, tasks, release notes, SQL, research notes, and patches. Do not keep old code repositories, `.git` folders, dependency folders, build output, local logs, or temporary runtime files in archive unless the user explicitly asks.

## Parent Docs Vs Requirement Docs

During a requirement, the user may ask to update how the workspace itself works. Use this decision rule:

Promote to parent docs when the lesson should apply to future requirements:

- Collaboration process and stage gates.
- Requirement/spec/task structure.
- Repository layout and active-code policy.
- Permission, role, menu, logging, deployment, or release hygiene rules.
- Environment mutation boundaries.
- Security and secret-handling rules.
- Repeated mistakes that should become checklist items.

Keep in the requirement folder when the content belongs to one feature:

- Business goal, scope, and acceptance criteria.
- Page design, fields, data schema, API shape, SQL, and rollout for that feature.
- Temporary decisions, rejected options, and feature-specific tradeoffs.
- Test results, release notes, and environment notes for that feature.
- Prompt examples or sample payloads that are not universal rules.

When unsure, write the detail into the requirement first and add a short parent-doc rule only if the same issue would clearly affect future work.

## Workflow Repository Mirror

The shareable workflow repository is:

```text
ZackZouRM/workflow
```

Branches are per-maintainer to avoid multi-agent overwrites: `codex` is maintained by Codex and **must never be touched by Claude**; `claude-code` is the Claude-maintained branch; `main` is the integration branch. Claude pushes its workflow-doc updates to `claude-code` only. Pushing to ZackZouRM-owned repos requires the owner's own credential with the URL carrying the username — `https://ZackZouRM@github.com/ZackZouRM/workflow.git` (a username-less URL resolves to the wrong stored account and 403s; a fine-grained PAT from a different account cannot push here at all).

Mirror only the materials needed to understand and reuse the working method:

- `AGENTS.md`
- `docs/` (parent-level docs, `docs/templates/`, `docs/requirements/README.md`)
- A short `README.md` explaining what is included and excluded.

Do not mirror concrete requirement folders (`docs/requirements/<slug>/`) by default — they can contain SQL, deployment notes, internal hostnames, or temporary decisions. Include a specific requirement folder only when the user explicitly asks, and after sanitizing it.

Do not mirror active code repositories, archived code repositories, dependency folders, build output, runtime logs, `.git` folders, `.local`, credentials, environment access notes, or real secrets.

Archived local work may contain old SQL notes, deployment notes, internal hostnames, or temporary patches. Keep it local by default. If the user explicitly wants archived material shared, sanitize it first and explain what was removed.

Before pushing the workflow mirror:

- Refresh the mirror from the current OMS parent docs.
- Confirm the target remote and branch. If the local mirror checkout does not exist yet, clone `ZackZouRM/workflow` and check out `claude-code`.
- Run a sensitive-information scan for API keys, passwords, database hosts, local environment files, and private keys.
- Commit only the shareable documentation set.
- Push to the Claude-maintained branch `claude-code` (never `codex`).
