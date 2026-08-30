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

Every meaningful requirement gets its own folder when the work needs to survive across sessions, be handed off, or affect shared systems:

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

The slug should be short, lowercase, and stable, such as `navigation-management` or `features-page-factory`. If the user gives only a Chinese name, choose a clear English slug and keep the Chinese name in `spec.md`.

## Requirement Size

Use the smallest document set that still makes the work safe. The artifact list is a toolbox, not a ceremony. Write documents because someone needs to read and rely on them, not because a checklist exists.

- S: small bug or narrow copy/config change. Usually enough: a short note in conversation or `test-notes.md` when verification matters.
- M: ordinary feature or admin page. Usually needs `spec.md`, an execution plan, `tasks.md`, and `design.md`/`design-preview.html` when there is visible UI.
- L: cross-repository, database, permission, AI, billing, deployment, or production-risk work. Strongly needs `architecture.md`, `tasks.md`, `release.md`, `test-notes.md`, and `sql/` when database changes are involved.

For code with integration complexity, there must be an execution plan before touching real code. The plan should name the existing classes, APIs, tables, files, and deployment/runtime pieces that will change, and should list the details requiring user sign-off. A one-line copy fix or isolated bug fix does not need this gate.

## Requirement Authority And Revisions

Maintain one source of truth for each contract. Follow-up requirement folders should describe their own delta and link to the owning contract; they should not duplicate a large schema or require two specs to remain textually identical. When ownership moves, update the old location to a reference instead of keeping two authoritative copies.

Incoming specs, review edits, downloaded Markdown files, and another agent's rewritten document are change proposals. Diff them against the current workspace version before editing. Apply the explicit additions, removals, and replacements requested by the user while retaining unrelated decisions that were confirmed or delivered later. A large deletion caused by an older base document is a conflict to report, not implicit permission to roll back scope.

Classify wording by consequence:

- Hard invariant: use `must`/`never` only when violating it would break a confirmed business contract, security boundary, data integrity, compatibility promise, or release safety rule.
- Scoped rollout rule: name the affected write path, read path, API version, environment, migration phase, or expiry condition.
- Preferred approach: use `prefer`, `normally`, or `when practical`, and allow evidence-backed exceptions.

For an evolved persisted contract, document new-write behavior, historical-read compatibility, migration behavior, and cleanup criteria separately. Do not turn a new canonical write format into an immediate ban on reading historical data unless migration completion and all consumers have been verified.

## Stages

### 1. Requirement Clarification

Output: `spec.md`

Capture the goal, background, user-facing behavior, scope, data, APIs, permissions, environment impact, edge cases, and acceptance criteria in proportion to the change. Unknowns that affect the design or risk should be listed as pending questions instead of being guessed. Do not expand a small follow-up into a rewrite of the full historical requirement.

### 2. Design Proposal

Output: `design.md`; for visible UI, also `design-preview.html`

Explain the intended product and technical design in plain language. Include page behavior, workflows, data structures, API contracts, permissions, AI behavior, error states, and user-visible tradeoffs.

For pages, admin tools, public tools, and other visible workflows, provide a static HTML preview. The preview should show the basic color direction, layout, typography scale, core controls, and one or two important local components or states. It does not need complete business logic or full interaction, but it should be readable in a browser and concrete enough for visual confirmation.

This is the main stage where the user should be able to read and confirm the approach before coding starts.

### 3. Architecture And Impact

Output: `architecture.md`

Strongly recommended for L-size requirements. Identify affected repositories, services, database tables, menus, permissions, runtime variables, deployment files, third-party services, and rollback boundaries.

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

For a production database execution, confirmation is not the only gate. Before writing, `release.md` or `test-notes.md` must record the exact target schema/table, allowed columns, stable match rule, expected matched/changed counts, intentionally excluded fields, rollback path, and the live API or UI path that will prove the business behavior. Execute only the reviewed SQL artifact; after success, preserve its exact hash and record both database and consumer-path verification.

When a requirement has been validated against the test database and is moving to production, prepare the test-to-production database handoff by default. This is required even if the user does not explicitly ask for SQL in that turn. If no production database change is needed, write that conclusion down with the verification basis instead of leaving the SQL section empty.

For multi-repository releases, `release.md` must include a repository matrix:

- Repository and target branch.
- Source branch or commit being released.
- Whether the repository has intended changes compared with the target branch.
- Whether it has been pushed.
- Whether the running environment has deployed that commit or static bundle.
- Remaining manual steps.

Do not mark a repository as "not needed" based only on a clean worktree. Compare the target branch with the source branch or candidate commit.

For OMS branch shorthand, "前端" means `glb_site` only. `glb_admin` is the admin console and should appear as its own row in the release matrix, normally targeting `new_master` for production unless the user explicitly requests a different branch.

For `glb_site`, define the branch lifecycle by the user's requirement wave. One continuous wave of related changes gets exactly one pure Zack requirement branch based on the latest `origin/glb_v3`; local verification, TEST handoff, follow-up fixes, and production handoff all update that same branch. Production delivery closes the wave. The next unrelated request starts a new wave and gets a new accurately named branch. The branch name must describe the current requirement, must not be inherited from an unrelated branch merely because that branch is checked out locally, and must not use environment suffixes such as `_test`, `_newtest`, or `_prod`. When the user says to update the existing/original branch, resolve that phrase to the branch assigned to the current wave. If none exists, propose the correct requirement name before the first remote push instead of borrowing an old branch. Push only the requirement's own commits and diff; do not merge or rebase `newtest` into it, and do not create side branches or a second environment-specific branch unless the user explicitly asks. Environment owners may integrate the pure branch into `newtest` or `glb_v3` separately.

The public site has two separate TEST lanes and the site/profile/API tuple decides which one is relevant: `test` + `.env.test` serves `https://test2026.glbgpt.com` and uses the `api2-test.glbgpt.com`/`api3-test.glbgpt.com` family; `newtest` + `.env.newtest` serves `https://tw.broly.ai` and uses `https://tw.broly.ai` for public/API requests, `https://toms.broly.ai/oms-api/` for OMS, and `https://tw.broly.ai/features-api` for Features API. `testtapi2.broly.ai` is retired for newtest and may remain only in historical evidence. Never treat a successful merge to one branch as delivery to the other. A request that only says “测试” must be clarified against the intended site before choosing a target.

### 8. Release Closeout

After production deployment is confirmed, close the requirement around the latest production baseline:

- Leave or return each primary checkout to the repository's latest deployed production baseline unless the next requirement explicitly names another source. `glb_site` normally starts from `glb_v3`; backend/admin repositories use the production branch confirmed by the latest deployment context.
- Remove completed dated feature/release branches and disposable worktrees after checking that they contain no still-needed unique commits or uncommitted work.
- Keep long-lived environment integration branches such as `test` and `newtest`; they are TEST delivery targets, not disposable branches and not the automatic starting point for the next requirement.
- On the next TEST delivery for backend/admin repositories, reconcile the production-based candidate into the existing TEST branch. Carry missing production fixes forward, retain unrelated TEST-only work, and resolve only genuine overlaps with the current requirement; do not reset TEST to production or remove code merely because production lacks it. For `glb_site`, push the pure `glb_v3`-based requirement branch without importing `newtest` history.
- For the user's standard OMS direct-TEST flow, `glb_admin`, `yanfa-oms`, and `yanfa-feature-api` use the existing primary checkout and push `test` directly after reconciliation and checks; do not create a dated requirement branch unless explicitly requested. This does not change the branch-handoff rule for `glb_site` and `yanfa-ai-api`.
- Stop obsolete task-started local services. A later requirement must restart services from its own checked-out baseline and verify the compiled frontend API route.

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

Once the user explicitly selects an isolated workspace, that choice overrides the normal “use the primary checkout” rule for the complete requirement lifecycle. Record the workspace slug, absolute repository paths, source baselines, and assigned requirement branches in `architecture.md`, `tasks.md`, or `test-notes.md`. From that point through local acceptance, TEST handoff, follow-up debugging, and production closeout, use only those recorded repositories for source inspection, changes, builds, started services, artifacts, commits, and pushes. The primary checkout belongs to other sequential work and must not be used as a fallback. Change this binding only when the user explicitly ends the isolated lifecycle or directs the requirement to another checkout.

Use the following identity gate before each build, start, debug session, or release audit:

1. Resolve the repository's absolute path and confirm it is under the recorded `workspaces/<requirement-slug>/` root.
2. Record the current branch and `HEAD`; compare them with the requirement notes and remote handoff branch.
3. Record the exact jar, `.next`, standalone bundle, container context, or other artifact path. Rebuild when the artifact cannot be tied to the current isolated checkout and `HEAD`.
4. Inspect every task-owned process command line and working directory. Stop and replace a process that came from the primary checkout; never treat a matching port as sufficient identity.
5. Before push, run status, ancestry, branch-only commit, file-diff, runtime-configuration, and secret/local-override checks from the isolated repositories themselves.

An identity-gate failure is a stop condition, not a warning. Do not continue local acceptance or TEST delivery with a mixed primary/isolated topology.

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
- Parent-level `docs/*.md`
- `docs/templates/`
- `docs/requirements/README.md`
- A short `README.md` explaining what is included and excluded.

Do not mirror concrete requirement folders by default. Requirement folders can contain SQL, deployment notes, internal hostnames, temporary decisions, or environment-specific handoff details. Include a concrete requirement folder only when the user explicitly asks for it and after sanitizing it.

Do not mirror active code repositories, archived code repositories, dependency folders, build output, runtime logs, `.git` folders, `.local`, credentials, environment access notes, or real secrets.

Archived local work may contain old SQL notes, deployment notes, internal hostnames, or temporary patches. Keep it local by default. If the user explicitly wants archived material shared, sanitize it first and explain what was removed.

Before pushing the workflow mirror:

- Refresh the mirror from the current OMS parent docs.
- Confirm the target remote and branch.
- If the local workflow mirror does not exist, clone `ZackZouRM/workflow` and check out `codex`.
- Run a sensitive-information scan for API keys, passwords, database hosts, local environment files, and private keys.
- Commit only the shareable documentation set.
- Push to `origin codex`.
