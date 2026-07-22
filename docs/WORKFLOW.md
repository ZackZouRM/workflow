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
