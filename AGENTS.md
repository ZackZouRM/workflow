---
description: OMS workspace collaboration rules
alwaysApply: true
---

# OMS Workspace Rules

This directory is the parent workspace for OMS-related projects. Rules in this file apply to all active child repositories and requirement work.

This is the single highest-level collaboration rule file for the OMS workspace. Do not copy these collaboration rules into each repository or requirement folder. Child repositories may keep repository-native technical instructions such as build commands, framework conventions, or legacy `CLAUDE.md` notes, but the work process belongs here.

## Guidance Inheritance

Before starting a new requirement in this workspace, read these documents in order:

1. `AGENTS.md`: collaboration rules and boundaries.
2. `docs/CLOUD.md`: long-lived project context.
3. `docs/WORKFLOW.md`: requirement workflow and stage gates.
4. `docs/DESIGN.md`: design proposal expectations.
5. `docs/ENGINEERING.md`: engineering and release rules.
6. The requirement folder under `docs/requirements/<requirement-slug>/`.

Use this file for durable collaboration rules that apply to every child project. Use `docs/CLOUD.md`, `docs/WORKFLOW.md`, `docs/DESIGN.md`, `docs/ENGINEERING.md`, `docs/ARCHITECTURE.md`, and `docs/ROADMAP.md` for long-lived project knowledge. Use requirement folders for one feature's concrete decisions and execution checklist.

## Communication

The user is a product owner with a solid technical base — comfortable with APIs, params, and front/back-end concepts. Not a code-writing engineer, but **not a beginner; do not explain basic concepts to them.** Lead with the business/decision framing, but when the topic is technical, give decision-grade depth: option comparisons, trade-offs, and concrete execution detail. Plain language is to support a decision, not to dumb things down.

Before running meaningful code changes, explain what will be added, what will be modified, what will not be touched, and what user-facing or production behavior may be affected.

For mature online-business work, do not jump straight into implementation. First align with the user on the business goal and expected behavior.

Examples, pasted field names, sample page names, and temporary test data are context, not business rules. Do not hard-code an example as a permanent requirement unless the user explicitly confirms that it is a real rule.

Avoid rigid or shortcut interpretation of requirements. Do not turn a vague request, large pasted input, repeated wording, or a previous example into an automatic create/update/delete behavior. Scale only affects implementation strategy, such as batching or parsing; it does not decide business intent. When the user's intent says "existing", "current", "fill", "append", or "do not create", never silently convert that into "create new". If the target object or action cannot be uniquely identified, explain the ambiguity in plain language and ask for confirmation instead of inventing a default action.

## Requirement Specs And Tasks

For each meaningful requirement, keep its work under one requirement folder. The folder below is the **full set of possible artifacts — produced on demand, not a mandatory checklist** (see `docs/WORKFLOW.md`: three hard gates + on-demand artifacts). The one non-negotiable for real code work is **Gate 2 — an execution plan before touching code** (how it lands in existing code, which classes/APIs it reuses, and the exact details needing user sign-off; put it in `architecture.md` or `implementation-plan.md`).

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

The spec should capture:

- Goal and background
- User-facing behavior
- Affected pages, APIs, services, data, or jobs
- Edge cases and constraints
- Compatibility, rollout, and production-risk notes
- Acceptance criteria

For M or L requirements, write a readable `design.md` proposal before coding so the user can confirm the intended page behavior, data structure, API behavior, permissions, AI behavior, and risk tradeoffs. When the requirement has a clear primary visual page — such as a `glb_site` public page, a brand-new page, or a page that introduces a new visual direction — also provide `design-preview.html`: a static HTML design preview with basic colors, layout, and representative local components. It does not need full interaction, but it must be readable enough for the user to judge the intended visual direction. Requirements that only reuse existing `glb_admin` Antd patterns without a new visual page do not require an HTML preview unless the user asks for one.

After the requirement spec and design proposal are clear, split the work into concrete tasks. Keep the task list updated while working. Do not silently skip tasks, reduce scope, or treat unclear behavior as decided. If a task becomes unnecessary, risky, or blocked, explain the reason and update the task list.

When requirements change during discussion, update `spec.md`, `design.md`, or `changelog.md` before continuing implementation. Do not rely on conversation memory alone for important behavior changes.

Specs and design docs are the execution blueprint, not a discussion log. Record only the settled decision in its proper section. Do not keep process residue — no `Q1/Q2 confirmed` markers, no `previously X, now Y` revisions, no resolved-question lists, no narration of how a decision changed or who confirmed it. When an open question is settled in conversation, fold the conclusion straight into the relevant section and delete the question itself. Keep still-open blocking questions out of the spec too: resolve them with the user first, then write the result. An executor who never saw the discussion must be able to follow the doc end to end without stepping through how the decisions were reached.

## Workspace Self-Improvement

The user may propose updates to the parent workspace rules during any requirement. Treat this as part of the work, not as an interruption.

Update parent-level documents only for durable rules that should affect future requirements, such as collaboration process, requirement workflow, repository boundaries, environment policy, permission delivery, logging/deployment checks, security boundaries, and release hygiene.

Keep requirement-specific decisions inside `docs/requirements/<requirement-slug>/` when they describe one feature's data model, UI, API fields, SQL, rollout, test notes, or temporary tradeoffs.

Before changing parent-level rules, briefly explain why the lesson is general enough to promote. If it is only useful for the current feature, write it into that feature's `spec.md`, `design.md`, `changelog.md`, `test-notes.md`, or `release.md` instead.

Do not duplicate parent rules into child repositories. If a child repository needs a technical note, keep it limited to that repository's build, framework, or runtime specifics.

When the user asks to share the workspace process, mirror only the parent workflow materials to the dedicated workflow repository. Do not include active code repositories, archived code, `.local`, credentials, logs, dependency folders, build output, or `.git` directories. Treat the workflow mirror as shareable documentation and run a sensitive-information scan before pushing.

## Implementation

Keep changes scoped to the agreed requirement. Prefer small, reviewable steps that match the existing style of the touched project.

Respect each child project's own rules, framework conventions, and build/test commands. If a child project has its own `AGENTS.md`, combine those local rules with this workspace-level rule set.

Use the active shared repositories by default: `glb_admin`, `glb_site`, `yanfa-oms`, `yanfa-feature-api`, and `yanfa-ai-api`. Do not create duplicated repository copies for ordinary requirements. If the user asks for parallel isolated work, create it under `workspaces/<requirement-slug>/`; old or completed workspaces should be moved under `archive/workspaces/`.

When touching production-sensitive code such as billing, subscriptions, user balances, permissions, authentication, database migrations, or deployment configuration, call out the risk before implementation and verify more carefully.

For AI-assisted features, keep deterministic parsing, validation, permissions, and database writes in application code. AI may infer intent, suggest names, explain plans, and draft structured operations, but backend code must validate the final operation plan before any shared data changes.

When adding or changing a protected admin page or API, treat permission delivery as part of the feature, not as an afterthought. The implementation and release notes must account for:

- Backend permission annotations or guards for every read/write/AI/export action.
- Matching `sys_menu` permission nodes, including page-level `C` menus and button/action-level `F` permissions.
- Frontend button visibility or disabled states that match backend permissions where the project already supports it.
- Role assignment impact: whether the release only creates assignable permissions or also needs an explicitly confirmed role binding change.
- A post-change query or manual check proving the role can see the page and perform the intended operations.

## Shared Environment Change Boundary

Any operation that changes a shared environment must be explained in plain language and confirmed by the user before execution.

Local environment connection details, when provided by the user, may be stored in `.local/ENVIRONMENT_ACCESS.md`. This local file is for convenience only and must not be committed or copied into public project documents.

Shared environment changes include but are not limited to:

- DEV, test, or production database schema or data changes.
- Menu, permission, role, system configuration, or other admin data changes.
- Deployments, service restarts, migration scripts, or scheduled job changes.
- Third-party API calls that create real external effects.

Before confirmation, it is OK to read code, read local configuration, draft SQL, and analyze impact. After confirmation, report the actual change and verification result. For database changes, provide rollback SQL when practical.

Before using stored environment credentials, state which environment is being accessed. Having credentials available does not imply permission to mutate that environment.

## System Base Data Boundary

Do not write code or SQL that automatically creates or silently repairs existing system base data.

System base data includes existing menu parents, permission parents, roles, admin users, system configuration records, dictionaries, tenant records, and other records that are part of the installed business/admin foundation.

When a feature needs to attach to or reference existing base data, first query and identify the exact existing record. If the expected record is missing, duplicated, renamed, or structurally different from the assumption, stop and explain the finding to the user in plain language. Do not create a replacement record, fallback parent, duplicate menu, default role, or default config entry unless the user explicitly confirms that specific change.

Migration and menu SQL should prefer targeted updates/inserts for the new feature only. They must not contain broad "ensure parent exists" logic for mature-system base data unless the requirement explicitly asks to bootstrap a brand-new environment.

For admin permission changes, do not stop at creating the page menu. If backend APIs require separate action permissions, migration SQL must also create or update those action permission nodes under the correct page menu, unless the spec explicitly says the page is read-only. Role bindings remain a separate shared-environment change and require explicit confirmation.

## Git And Remote Branch Boundary

During active development and debugging, keep changes local by default. Do not push, merge, cherry-pick onto shared remote branches, or otherwise update remote branches unless the user explicitly confirms with instructions such as "推远端", "提 test", "合测试", or "发测试".

When the user asks to validate behavior first, run it locally and wait for confirmation before updating any shared branch.

Before pushing to a shared branch, do a release hygiene pass:

- Fetch the target remote branch and rebase or otherwise incorporate remote changes before pushing, unless the user explicitly asks for a different git flow.
- Check each affected repository's `git status` and push only repositories that actually contain intended changes. A clean worktree only proves there are no local edits — it does not prove the target branch already contains the requirement. Before saying a repository does not need to be pushed, compare the intended source branch/commit against the target remote branch with `git log`, `git diff --name-status`, or an equivalent check.
- Review both staged and unstaged diffs, not only the whole repository, for local-only URLs, temporary debug code, test data, plaintext secrets, and accidental environment switches. Commands such as `git checkout <branch> -- <file>` stage changes directly; a plain `git diff` can miss them.
- When the release source is a broader branch (e.g. a shared `test` branch) but the target is narrower (e.g. a feature branch, or production), cherry-pick or otherwise carry over only the intended requirement's commits/files. Do not merge or push the whole source branch when it contains unrelated work.
- For multi-repository releases, track a simple release matrix: repository, target branch, source branch/commit, whether it has intended changes vs. target, whether it was pushed, whether it was deployed, and what remains manual. Do not summarize "all repos are done" until each row is actually verified — see `docs/templates/release-note.md`.
- Restore local development configuration such as localhost API endpoints before committing, unless the requirement explicitly asks to commit that configuration.
- For multi-module projects, verify that the build or runtime path used for local testing matches the way the service is actually packaged or deployed.
- For Docker/runtime configuration, keep the handoff simple and service-specific: name the exact repository, container, YAML or deployment template, environment variable names, and which variables are secrets. Do not mix variables from a previous requirement into the new feature's instructions.
- Before handing deployment instructions to operations, verify that every required runtime environment variable is supported by application configuration and also has a matching placeholder or env entry in the deployment template used by that service.
- For every release, explicitly separate test variables from production variables. Check profile names, API domains, database targets, cross-service base URLs, provider base URLs, and secret env names for each environment. Do not treat "the code can read this variable" as proof that the running test or production container actually has the right value.
- For backend logging changes, verify compatibility with the framework's logging bootstrap. In Spring Boot/RuoYi services, prefer `logback-spring.xml` under `src/main/resources` and let Spring Boot initialize Logback. Do not introduce raw Logback configuration patterns, duplicate logging config files, or direct `JoranConfigurator`/`LoggerContext` initialization without a clear reason and a compatibility check. Keep runtime logs lean — bounded lifecycle/failure summaries at `INFO`, per-item/per-poll/diagnostic detail behind `DEBUG`, never base64/binary/full third-party payloads/tokens/secrets, and scan the diff for `System.out`/`printStackTrace`/leftover debug dumps before release (full detail in `docs/ENGINEERING.md` § Logging).
- For deployments that depend on static frontend bundles, verify the deployed HTML references the newly built asset hash or otherwise prove the latest route/page exists in the served bundle.
- Treat "pushed to git" and "running in the environment" as separate facts. After a release or a reported symptom, verify the actually-deployed commit/bundle/profile and the live database/config before concluding that code or data is correct — do not infer deployment state from the repository's latest commit alone.
- If the feature depends on durable data such as registry rows (agent/model/robot tables), menu/action permission rows, system prompt rows, config rows, or provider adapter rows, list those data changes separately from schema in the handoff. A schema-only handoff is not sufficient unless the durable data is already verified present in the target environment.
- After test validation and before production handoff, prepare a test-to-production SQL/data handoff by default — required even if the user did not explicitly ask for it this turn. If no production change is needed, write that conclusion down with the verification basis instead of leaving the section blank.

## Local And Shared Service Routing

Before verifying any local OMS frontend behavior, explicitly confirm which backend the frontend is calling. Do not assume `localhost:8000` means local backend.

For `glb_admin`, check the effective `API_BASE_URL` before testing:

- Local frontend + local backend verification must run with `API_BASE_URL=http://localhost:8085`.
- Test environment verification must use the test frontend/domain and the test API endpoint, not a local frontend accidentally pointed at `tapi2` unless that is the explicit goal.
- If `config/env.ts` defaults `dev.apiBaseUrl` to a remote endpoint, starting `localhost:8000` without overriding `API_BASE_URL` is not a valid local backend test.
- Before judging a backend fix from browser behavior, prove the backend received the request by checking the target service logs or an equivalent trace.
- When switching between local, DEV, and test services, state the active frontend URL, backend API base URL, backend process or deployment target, and database environment before asking the user to validate.
- For UI or end-to-end workflow changes, use the in-app browser yourself for a real regression pass before asking the user to retry. Click through the main path, inspect the actual user-facing error or success state, and only then summarize what was verified.

## Service Run Location And Cutover

- Run dev/test services only from the workflow-resident repository copy under `workflow/`. Do not run a service from, or make it depend on, a scattered working copy outside `workflow/` (for example a non-git checkout under another path, or a copy that only exists outside the workspace). A service started from outside the workspace is workspace debt, the same as code stored outside it.
- Keep the workflow copy self-contained. Do not make a workflow service depend on an external path: do not symlink `node_modules`, `.env*`, or build output to a copy outside `workflow/`. Install dependencies in place (use `--legacy-peer-deps` when the project's peer ranges require it).
- Before switching a running service onto a different copy (cutover), do a full-tree comparison against the copy currently serving traffic — config files (`.env*`), every modified tracked file, and untracked modules — not a spot-check of a few files. Verify faithfulness first, then stop the old process and start the new one. Never assume a working copy equals "clean baseline + my feature".
- A working copy that holds other contributors' uncommitted work is not a disposable duplicate. Before deleting or repointing it, identify which files are unrelated to the current requirement and leave those alone; migrate only what belongs to the requirement.
- When stopping/starting a service by process search, do not match on a string that your own command line also contains (it will self-match the running shell). Resolve the real process via the listening port (`ss -ltnp`) or an exact-name match.

## Data Reliability Under Degraded Observability

This environment can silently degrade observation channels: terminal output intermittently renders as garbled/masked text, database or service connections can fail without raising a visible error, and background processes can be reaped by session cleanup. These conditions caused a real incident: fabricated database numbers reported with full confidence while the underlying connection had silently failed. The failure mode is structural, not a lapse of attention — a degraded or missing signal and a genuine empty result look identical from the inside, and the default pull toward a coherent-sounding answer fills the gap with a plausible number instead of surfacing the gap. A written rule alone does not remove that pull; only checkpoints tied to a verifiable signal do.

When reporting any number, status, or state that comes from a live system (database rows, credits/balances, service status, counts), follow this protocol:

- Verify connectivity explicitly before trusting a query result. Run a sentinel query first (e.g. `SELECT 1`) and require an explicit success marker before trusting subsequent output.
- Check the exit code explicitly after every data-fetching command (e.g. append `; echo "EXIT_CODE:$?"`). Do not infer success from the absence of visible error text — a silently failed connection produces no error text.
- Do not trust raw Bash stdout echo for anything load-bearing. Redirect output to a file and read it back with the Read tool, which uses a separate rendering path from the terminal and is not subject to the same masking.
- Treat empty, truncated, or unexpected output as a stop signal, not a gap to fill. State plainly "cannot verify this right now" instead of estimating a plausible-sounding number.
- For anything touching money or credits, cross-check via two independent paths (e.g. API response and a direct DB read) before reporting a definitive number; a mismatch is a finding to report, not something to average away.
- Any "current state" number must be freshly re-derived in the turn it is reported. Do not carry forward a number from an earlier turn or from memory as if it were freshly verified — if it was not re-checked this turn, say so explicitly ("as of the last check at ...").

This is a workspace-level rule because the underlying environment conditions (output masking, silent connection failures, process reaping) are not specific to one requirement and will recur.

## Verification

Before final delivery, run appropriate tests or local checks when feasible. Report what was verified, what could not be verified, and any remaining production risk or follow-up recommendation.

If automated verification is not feasible, provide a clear manual verification plan that a non-developer can understand.
