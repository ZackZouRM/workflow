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
  architecture.md
  tasks.md
  changelog.md
  test-notes.md
  release.md
  sql/
```

The slug should be short, lowercase, and stable, such as `navigation-management` or `features-page-factory`. If the user gives only a Chinese name, choose a clear English slug and keep the Chinese name in `spec.md`.

## Requirement Size

Use the smallest document set that still makes the work safe.

- S: small bug or narrow copy/config change. Required: `spec.md`, `tasks.md`, `test-notes.md`.
- M: ordinary feature or admin page. Required: S plus `design.md` and `release.md`.
- L: cross-repository, database, permission, AI, billing, deployment, or production-risk work. Required: all files, including `architecture.md` and `sql/`.

## Stages

### 1. Requirement Clarification

Output: `spec.md`

Capture the goal, background, user-facing behavior, scope, data, APIs, permissions, environment impact, edge cases, and acceptance criteria. Unknowns should be listed as pending questions instead of being guessed.

### 2. Design Proposal

Output: `design.md`

Explain the intended product and technical design in plain language. Include page behavior, workflows, data structures, API contracts, permissions, AI behavior, error states, and user-visible tradeoffs.

This is the main stage where the user should be able to read and confirm the approach before coding starts.

### 3. Architecture And Impact

Output: `architecture.md`

Required for L-size requirements. Identify affected repositories, services, database tables, menus, permissions, runtime variables, deployment files, third-party services, and rollback boundaries.

### 4. Task Breakdown

Output: `tasks.md`

Split the work into concrete tasks with status. Keep it updated during implementation. If scope changes, update the task list instead of silently skipping work.

### 5. Implementation

Output: code plus `changelog.md`

Before meaningful code changes, explain what will be added, what will be modified, what will not be touched, and what behavior may change.

During implementation, keep changes scoped to the confirmed requirement. Record material requirement changes in `changelog.md`.

### 6. Verification

Output: `test-notes.md`

Record automated checks, manual checks, browser checks, database checks, and anything not verified. Include the actual frontend URL, API base URL, backend target, and database target when browser or environment behavior matters.

### 7. Release Preparation

Output: `release.md` and `sql/`

Release notes must include branch/commit expectations, build commands, deployment/runtime variables, SQL, permission matrix, role-binding status, verification evidence, rollback notes, and known risks.

Shared environment changes still require explicit user confirmation.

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

Use branch `codex` for Codex-maintained workflow docs unless the user asks for another branch.

Mirror only the materials needed to understand and reuse the working method:

- `AGENTS.md`
- `docs/`
- A short `README.md` explaining what is included and excluded.

Do not mirror active code repositories, archived code repositories, dependency folders, build output, runtime logs, `.git` folders, `.local`, credentials, environment access notes, or real secrets.

Archived local work may contain old SQL notes, deployment notes, internal hostnames, or temporary patches. Keep it local by default. If the user explicitly wants archived material shared, sanitize it first and explain what was removed.

Before pushing the workflow mirror:

- Refresh the mirror from the current OMS parent docs.
- Confirm the target remote and branch.
- Run a sensitive-information scan for API keys, passwords, database hosts, local environment files, and private keys.
- Commit only the shareable documentation set.
- Push to `origin codex`.
