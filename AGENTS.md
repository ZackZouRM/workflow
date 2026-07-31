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

The user is a product owner with a solid technical base. Explain requirements, implementation ideas, risks, and verification results in plain language first, but do not dumb down technical issues. When the topic is APIs, branches, SQL, runtime variables, or deployment, give decision-grade detail: concrete options, tradeoffs, exact files, commands, and remaining risks.

Before running meaningful code changes, explain what will be added, what will be modified, what will not be touched, and what user-facing or production behavior may be affected.

For mature online-business work, do not jump straight into implementation. First align with the user on the business goal and expected behavior.

Examples, pasted field names, sample page names, and temporary test data are context, not business rules. Do not hard-code an example as a permanent requirement unless the user explicitly confirms that it is a real rule.

Avoid rigid or shortcut interpretation of requirements. Do not turn a vague request, large pasted input, repeated wording, or a previous example into an automatic create/update/delete behavior. Scale only affects implementation strategy, such as batching or parsing; it does not decide business intent. When the user's intent says "existing", "current", "fill", "append", or "do not create", never silently convert that into "create new". If the target object or action cannot be uniquely identified, explain the ambiguity in plain language and ask for confirmation instead of inventing a default action.

## Requirement Specs And Tasks

For each meaningful requirement that needs to survive across sessions, be handed off, or affect shared systems, create or update a requirement folder before implementation. The folder below is the full set of possible artifacts, not a mandatory checklist for every tiny fix. Produce the artifacts that are useful for the work and for future handoff; for real code work with integration complexity, the non-negotiable artifact is an execution plan before coding.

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

For M or L requirements, write a readable `design.md` proposal before coding so the user can confirm the intended page behavior, data structure, API behavior, permissions, AI behavior, and risk tradeoffs. When the requirement includes a page, workflow, or visible user experience, also provide `design-preview.html`: a static HTML design preview with basic colors, layout, and representative local components. It does not need full interaction, but it must be readable enough for the user to judge the intended visual direction.

After the requirement spec and design proposal are clear, split the work into concrete tasks. Keep the task list updated while working. Do not silently skip tasks, reduce scope, or treat unclear behavior as decided. If a task becomes unnecessary, risky, or blocked, explain the reason and update the task list.

When requirements change during discussion, update `spec.md`, `design.md`, or `changelog.md` before continuing implementation. Do not rely on conversation memory alone for important behavior changes.

Requirement docs are execution blueprints, not diaries. Once a question is settled, fold the final decision into the relevant section instead of leaving process residue such as "Q1 confirmed", old rejected wording, or resolved-question lists. Keep still-open blocking questions out of final specs; resolve them first, then write the result.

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

For ordinary sequential requirements, work only in the existing primary repository directory and its existing local branch. Do not create a local branch, worktree, duplicated checkout, or safety-copy repository merely to pull the latest code, test locally, preserve a commit, or keep a change isolated. Phrases such as "拉本地", "本地验证", "从最新代码开始", or "对齐生产分支" mean update and use the existing primary checkout; they do not authorize creating another branch or worktree. Create a local branch/worktree only when the user explicitly asks for one because concurrent requirements need isolation. Create a release branch only at the release stage after the user explicitly requests that branch or remote delivery. Before creating either kind, state the repository, branch name, reason, and expected cleanup point.

At the start of a new ordinary requirement, use the latest deployed production branch as the development baseline unless the user explicitly names another source. For `glb_site`, this normally means the latest `origin/glb_v3`; for backend/admin repositories, identify and fetch the repository's current production branch from the latest release/deployment context rather than assuming that the previous local branch is current. Inspect local changes before changing baselines and never overwrite uncommitted work. A dated production release branch may contain the user's active or not-yet-merged work, so compare it with the production integration branch before deciding whether to continue on it or transplant the new requirement.

For backend/admin repositories, TEST delivery is a reconciliation step, not the development baseline and not a destructive branch reset. When the user asks to submit TEST, fetch both the production baseline and the target `test` branch, then integrate the production-based requirement candidate into the existing TEST branch. This reconciliation should carry production fixes that TEST is missing, including small changes previously released directly to production, while preserving TEST-only work. Do not force TEST to equal production, delete code merely because production does not contain it, or replace whole files to resolve a conflict. Ignore unrelated TEST-only differences unless they overlap the current requirement's files, APIs, data contracts, routing, or behavior; when they do overlap, resolve semantically so the current requirement remains intact and target-environment configuration and existing keys are preserved.

`glb_site` is an explicit exception to TEST reconciliation. Every `glb_site` requirement branch must start from the latest `origin/glb_v3` and remain a pure requirement branch containing only the intended requirement commits and file diff. One requirement has exactly one Zack branch. Its name identifies the requirement and must not carry environment suffixes such as `_test`, `_newtest`, `_prod`, or a second date/name created only for production. Use that same production-based branch for local verification, TEST handoff, and production handoff unless the user explicitly requests another branch. Never base, merge, rebase, or reconcile the requirement branch onto `newtest`, and never import unrelated `newtest` commits merely to make the branch resemble the test environment. When the user asks to push TEST, push or update the pure Zack requirement branch; deployment-side integration into `newtest` is outside Codex unless the user explicitly asks Codex to perform that separate integration. If an integration conflict is discovered, report the overlap instead of polluting the requirement branch with other work.

After switching a repository between materially different branches, remove stale generated output before runtime verification. In Maven multi-module services, run an appropriate `clean` build before packaging; an ordinary `package` can retain deleted resources or classes under old `target` directories and produce a jar that does not represent the checked-out branch. Apply the same principle to stale frontend build caches when the served bundle disagrees with the active source or environment.

After a requirement is confirmed deployed to production, close out its repository state against the latest production baseline, stop obsolete task-started services, and remove completed feature/release branches and disposable worktrees once they have been checked for unique commits or uncommitted files. Long-lived environment branches such as `test` and `newtest` are not release residue and must not be deleted, but they are integration targets rather than the default source for the next requirement. A dirty worktree may be force-removed only when the user explicitly confirms that its contents are no longer needed.

Local verification resources must also be closed out. Stop task-started frontend dev servers, Java services, temporary Redis instances, and other long-running processes once verification is complete unless the user explicitly asks to keep them available. Remove generated build/dependency caches from disposable workspaces when they are no longer needed, but never stop a pre-existing local service or delete a workspace that has uncommitted or unverified unique changes.

In OMS release shorthand, the user's word "前端" means the public main-site frontend `glb_site` only. `glb_admin` is the OMS admin console, not the shorthand frontend. Unless the user explicitly says otherwise, release `glb_admin` like the backend/admin repositories, directly to the requested target branch such as `master`.

For `glb_site` production delivery, never push directly to `glb_v3`. Fetch the latest `glb_v3` and update the same pure Zack requirement branch used for TEST, preserving only the intended frontend commits and file diff, then report the exact branch and commit for the user or release owner to merge. Do not rename the branch, append a production/test suffix, change its date merely because the environment changed, or create a second production-only branch unless the user explicitly requests it. A generic request such as "推生产", "生产分支", "和 glb_v3 对齐", or "按老规矩" does not authorize changing `glb_v3` itself. Direct `glb_v3` updates remain outside Codex unless the user explicitly overrides this rule and names the direct push in the same instruction.

Before every `glb_site` push, prove that the requirement branch is descended from the intended `origin/glb_v3` baseline and that its branch-only commits and file diff belong only to the current requirement. If an older requirement branch contains `newtest` ancestry, merges, or unrelated commits, rebuild that same remote branch from `glb_v3` and replay only the intended commits. When rewriting the remote branch, use `--force-with-lease` pinned to the inspected remote hash and report the old and new hashes; never use an unchecked force push.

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
- Check each affected repository's `git status` and push only repositories that actually contain intended changes.
- Do not equate "working tree clean" with "this repository has no release changes." Before saying a repository does not need to be pushed, compare the intended source branch/worktree against the target remote branch with `git log`, `git diff --name-status`, or an equivalent check.
- For multi-repository releases, maintain a simple release matrix: repository, intended target branch, source branch/commit, whether it contains intended changes, whether it was pushed, whether it was deployed, and what remains manual.
- Review the staged diff, not only the whole repository, for local-only URLs, temporary debug code, test data, plaintext secrets, and accidental environment switches.
- Treat existing target-branch runtime credentials as protected release baseline. A secret scan may block newly introduced credentials, but it is not permission to delete, blank, redact, replace with placeholders, or migrate plaintext keys that already exist in the target branch. Unless the user explicitly requests a configuration change, preserve those values byte-for-byte; during rebase/cherry-pick conflict resolution, keep the target branch's existing key values. Report security concerns separately instead of silently changing runtime configuration. Before push, compare key-bearing YAML/profile/deployment files between the target branch and the release candidate and confirm that unrelated releases leave them unchanged.
- Review both staged and unstaged diffs. Commands such as `git checkout <branch> -- <file>` can stage changes; a plain `git diff` can miss them.
- Restore local development configuration such as localhost API endpoints before committing, unless the requirement explicitly asks to commit that configuration.
- For multi-module projects, verify that the build or runtime path used for local testing matches the way the service is actually packaged or deployed.
- For Docker/runtime configuration, keep the handoff simple and service-specific: name the exact repository, container, YAML or deployment template, environment variable names, and which variables are secrets. Do not mix variables from a previous requirement into the new feature's instructions.
- Before handing deployment instructions to operations, verify that every required runtime environment variable is supported by application configuration and also has a matching placeholder or env entry in the deployment template used by that service.
- For every release, explicitly separate test variables from production variables. Check profile names, API domains, database targets, cross-service base URLs, provider base URLs, and secret env names for each environment. Do not treat "the code can read this variable" as proof that the running test or production container actually has the right value.
- Treat one environment's configuration as an atomic routing contract. Unless a cross-environment dependency is explicitly documented and approved, every browser-facing URL, server-only SSR/API base, sitemap/data-source endpoint, backend peer-service URL, database, cache, and provider route selected by a TEST build must target TEST, and the corresponding production values must target production. Inspect every effective variable individually, including both `NEXT_PUBLIC_*` variables and non-public build/runtime variables; one correctly configured sibling variable is never evidence that the rest are correct. Before push or deployment handoff, record the resolved environment-routing matrix and stop the release if TEST contains a production service host or production contains a TEST service host.
- For backend logging changes, verify compatibility with the framework's logging bootstrap. In Spring Boot/RuoYi services, prefer `logback-spring.xml` under `src/main/resources` and let Spring Boot initialize Logback. Do not introduce raw Logback configuration patterns, duplicate logging config files, or direct `JoranConfigurator`/`LoggerContext` initialization without a clear reason and a compatibility check.
- Keep backend runtime logs lean. In hot paths such as feature-api generation, media upload/optimization, provider polling, scheduled scans, and batch loops, use `INFO` only for bounded lifecycle summaries and failures; put detailed request/response, per-item, per-poll, and diagnostic logs behind `DEBUG`. Never log base64, binary/media content, large JSON payloads, full provider responses, tokens, secrets, or repeated loop output. Before release, scan the diff for temporary or noisy logs and remove, demote, or truncate them.
- For deployments that depend on static frontend bundles, verify the deployed HTML references the newly built asset hash or otherwise prove the latest route/page exists in the served bundle.
- Treat "pushed to git" and "running in the environment" as separate facts. After a release symptom, verify the deployed commit/bundle/profile and the live database/config before concluding that code or data is correct.
- If the feature depends on durable data such as model registry rows, menu/action permission rows, system prompt rows, config rows, or provider adapter rows, list those data changes separately from schema. A schema-only handoff is not sufficient unless the durable data is already verified in the target environment or the remaining behavior impact is explicitly called out.
- Before removing or renaming an adapter, provider code, enum value, permission code, config key, or other value referenced by durable data, run a read-only query against the target environment for every existing reference. Treat the code change and its durable-data migration as one compatibility unit: do not hand off a deployment order that can leave production rows pointing at code that no longer exists.
- After test validation and before production handoff, always prepare a test-to-production SQL handoff or an explicit no-database-change note. The handoff must separate schema, durable configuration/seed data, verification queries, and rollback notes, and must exclude test runtime records.

## Local And Shared Service Routing

Before verifying any local OMS frontend behavior, explicitly confirm which backend the frontend is calling. Do not assume `localhost:8000`, `localhost:3001`, or any other local URL means the page is calling a local backend.

For `glb_admin`, check the effective `API_BASE_URL` before testing:

- Local frontend + local backend verification must run with `API_BASE_URL=http://localhost:8085`.
- Test environment verification must use the test frontend/domain and the test API endpoint, not a local frontend accidentally pointed at `tapi2` unless that is the explicit goal.
- If `config/env.ts` defaults `dev.apiBaseUrl` to a remote endpoint, starting `localhost:8000` without overriding `API_BASE_URL` is not a valid local backend test.
- Do not reuse a frontend dev server left running by an earlier requirement without verifying its start time, source checkout, and compiled API base URL. Restart it after changing branches or environment variables, and prove the served bundle contains the intended local/test API base before asking the user to log in or validate behavior.
- For `glb_site` or generated public pages, check the effective public API variables before testing. In particular, Features Page Factory generation uses `NEXT_PUBLIC_FEATURES_API_URL`: local end-to-end tests may point this to a local `features-api`, test deployment should point to the test `features-api` base URL, and production deployment should point to the production `features-api` base URL.
- For backend services, verify the active Spring/profile or runtime mode as well as the YAML being edited. A value present in `application-newtest.yml`, `application-newprod.yml`, or a deployment YAML does not prove the running container is using that profile or receiving that environment variable.
- Before judging a backend fix from browser behavior, prove the backend received the request by checking the target service logs or an equivalent trace.
- When switching between local, DEV, and test services, state the active frontend URL, backend API base URL, backend process or deployment target, and database environment before asking the user to validate.
- For UI or end-to-end workflow changes, use the in-app browser yourself for a real regression pass before asking the user to retry. Click through the main path, inspect the actual user-facing error or success state, and only then summarize what was verified.

## Verification

Before final delivery, run appropriate tests or local checks when feasible. Report what was verified, what could not be verified, and any remaining production risk or follow-up recommendation.

If automated verification is not feasible, provide a clear manual verification plan that a non-developer can understand.
