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

For every user-facing GlobalGPT product surface, implementation, and design preview, write the interface copy in natural English regardless of the language used to describe the requirement. Translate user examples and draft wording into concise English instead of copying non-English text into the UI. Use another interface language only when the user explicitly requests that localized version. This rule applies to product UI copy; requirement discussions and internal requirement documents may still use the language that communicates the decision most clearly.

In visual designs and HTML previews, do not use dashed or dotted borders, or long bare horizontal divider lines, as the primary way to separate content modules. Distinguish modules with their own subtle background colors, spacing, and hierarchy; use restrained solid borders only when they belong to an established component pattern.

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

Each behavior or data contract must have one authoritative home. A broader requirement and a follow-up requirement may reference each other, but must not both claim authority over duplicated text or be required to stay word-for-word identical. Put the complete contract in the requirement that owns it and keep only a short reference or impact summary elsewhere.

Treat an attached, reviewed, or externally edited requirement document as a proposed change set, not as a replacement for the current workspace version. Compare it with the current authoritative document and merge only the requested decisions. Preserve confirmed behavior outside the stated scope. If the proposal unexpectedly removes later requirements, whole sections, compatibility behavior, or acceptance criteria, report the deletion and resolve intent instead of accepting the draft as a new baseline.

Use absolute words such as `must`, `never`, `forbidden`, and `exactly one` only for a confirmed business invariant, safety/security boundary, data-integrity rule, or proven technical constraint. State the layer and lifecycle where the rule applies, such as new writes, persisted shape, public response, historical reads, migration, or post-migration cleanup. A preferred implementation or current rollout choice should remain a default or scoped decision rather than becoming an unqualified permanent prohibition.

For M or L requirements, write a readable `design.md` proposal before coding so the user can confirm the intended page behavior, data structure, API behavior, permissions, AI behavior, and risk tradeoffs. When the requirement includes a page, workflow, or visible user experience, also provide `design-preview.html`: a static HTML design preview with basic colors, layout, and representative local components. It does not need full interaction, but it must be readable enough for the user to judge the intended visual direction.

After the requirement spec and design proposal are clear, split the work into concrete tasks. Keep the task list updated while working. Do not silently skip tasks, reduce scope, or treat unclear behavior as decided. If a task becomes unnecessary, risky, or blocked, explain the reason and update the task list.

When discussion materially changes scope, a shared contract, data ownership, user-visible behavior, or release risk, update the owning `spec.md`, `design.md`, or `changelog.md` before implementing the affected part. A narrow bug fix or implementation clarification may be recorded after the fix, but before handoff when future work needs the decision. Do not rewrite an umbrella spec for every small follow-up, and do not rely on conversation memory alone for important behavior changes.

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

The user's explicit isolation instruction is a higher-priority exception to the primary-checkout default. Once the user says to “另起一套代码仓”, “单独拉代码仓”, “隔离开发”, or otherwise identifies a separate workspace for one requirement, record that workspace and its repositories in the requirement notes and treat them as the only code roots for that requirement until production closeout or an explicit user override. This boundary covers every read and write that can influence the result: source inspection, editing, dependency installation, build, test, local startup, debugging, packaging, release audit, commit, and push. Do not fall back to the primary checkout, its `target`/`.next` output, or one of its already-running processes because it is convenient or because the isolated artifact is unavailable. Other requirements may continue in the primary repositories without interference.

Before every build, service start, or release action in an isolated requirement, print or record a workspace identity tuple: absolute repository path, current branch, `HEAD`, and the exact artifact or bundle path being built, started, or delivered. For a previously built artifact, also verify its modification time or checksum against the current isolated `HEAD`. If any path falls outside the recorded isolated workspace, or the artifact cannot be tied to that checkout and commit, stop that action and rebuild from the correct repository. A clean working tree or a matching branch name does not prove repository identity.

Repository delivery ownership is split into two durable groups:

- The only OMS direct-integration repositories are `glb_admin`, `yanfa-oms`, and `yanfa-feature-api`. When the user requests TEST or production delivery for these repositories, Codex may reconcile and push directly to the requested environment branch, normally `test` for TEST and `new_master` for production, after the normal release checks and explicit delivery instruction.
- For the user's standard OMS TEST flow, use the existing primary checkout and update/commit/push `test` directly, then perform the deployment handoff or deployment action requested in the same instruction. Do not create a dated requirement branch for these three repositories unless the user explicitly asks for one. This direct-TEST rule does not apply to `glb_site` or `yanfa-ai-api`, which remain branch-handoff repositories.
- Public main-site repositories and services, including `glb_site` and `yanfa-ai-api`, are branch-handoff repositories. For TEST and production delivery, create or update an accurately named Zack requirement branch from the latest production baseline, push that branch, and wait for the repository owner or release owner to merge it. Do not push these repositories directly to `newtest`, `glb_v3`, `test`, `new_master`, or another environment/integration branch unless the user explicitly overrides this rule and names the direct target in the same instruction.

Use the same requirement branch through one continuous requirement lifecycle. A TEST handoff and a later production handoff update that branch rather than creating environment-suffixed or second dated branches, unless the user explicitly requests a new branch. Branch names use `YYYYMMDD_zack_<requirement_slug>` and describe the requirement, not the target environment.

Once a requirement branch has been pushed to a remote and handed to another person, its published commit history is immutable. To bring it up to date with the production baseline, fetch and merge the production branch into the existing requirement branch; do not rebase the published commits, reset the remote branch, or force-push a rewritten equivalent history. Git conflict detection follows commit ancestry, not author or identical file content, so replacing published SHAs creates guaranteed divergence and fake `both added` conflicts for existing clones. Before any exceptional history repair, stop, preserve and compare all local/remote unique commits, coordinate with the branch consumers, and obtain explicit user approval. If a remote branch was already rewritten, consumers must first safeguard any unique local work and then realign with `git fetch` plus an explicit reset to the inspected remote hash rather than using `git pull` to create a mixed-history merge.

For ordinary sequential requirements, work only in the existing primary repository directory and its existing local branch. Do not create a local branch, worktree, duplicated checkout, or safety-copy repository merely to pull the latest code, test locally, preserve a commit, or keep a change isolated. Phrases such as "拉本地", "本地验证", "从最新代码开始", or "对齐生产分支" mean update and use the existing primary checkout; they do not authorize creating another branch or worktree. Create a local branch/worktree only when the user explicitly asks for one because concurrent requirements need isolation. Create a release branch only at the release stage after the user explicitly requests that branch or remote delivery. Before creating either kind, state the repository, branch name, reason, and expected cleanup point.

At the start of a new ordinary requirement, use the latest deployed production branch as the development baseline unless the user explicitly names another source. For `glb_site`, this normally means the latest `origin/glb_v3`; for backend/admin repositories, identify and fetch the repository's current production branch from the latest release/deployment context rather than assuming that the previous local branch is current. Inspect local changes before changing baselines and never overwrite uncommitted work. A dated production release branch may contain the user's active or not-yet-merged work, so compare it with the production integration branch before deciding whether to continue on it or transplant the new requirement.

Borrowed-branch work is a narrow exception to the default production-baseline rules. When the user explicitly asks Codex to pull, continue, or modify another person's existing remote branch, treat that branch's remote HEAD at the moment of handoff as the immutable development baseline, not merely as a delivery target. Record the exact branch and handoff commit before changing code. Preserve that commit's complete ancestry and existing contents, and add only the newly requested changes on top; do not rebuild, rebase, or transplant the borrowed branch onto a production, TEST, or other integration branch merely to make its history cleaner or newer. This exception takes precedence over later default instructions that would otherwise require a production-based requirement branch, but it applies only when the user clearly identifies the existing branch as the source being continued, not whenever a branch name is mentioned. Before pushing, fetch the borrowed remote branch again: if its HEAD is unchanged, push with a lease anchored to the recorded handoff/current remote hash; if the owner has added commits, preserve and reconcile those newer branch commits rather than overwriting them. Separately imported `test`/`newtest` commits remain prohibited unless the user explicitly requests that integration; ancestry already present at the recorded handoff is inherited branch history and must not be silently removed.

For the three OMS direct-integration repositories, TEST delivery is a reconciliation step, not the development baseline and not a destructive branch reset. When the user asks to submit TEST, fetch both the production baseline and the target `test` branch, then integrate the production-based requirement candidate into the existing TEST branch. This reconciliation should carry production fixes that TEST is missing, including small changes previously released directly to production, while preserving TEST-only work. Do not force TEST to equal production, delete code merely because production does not contain it, or replace whole files to resolve a conflict. Ignore unrelated TEST-only differences unless they overlap the current requirement's files, APIs, data contracts, routing, or behavior; when they do overlap, resolve semantically so the current requirement remains intact and target-environment configuration and existing keys are preserved.

When the user explicitly selects the standard direct-TEST flow above, the primary checkout may be reconciled directly onto `test` and pushed without a separate requirement branch; the same ancestry, conflict, staged-diff, environment-routing, and deployment checks still apply.

`glb_site` is an explicit exception to TEST reconciliation. Treat one continuous wave of related user requests as one requirement lifecycle: create one accurately named Zack branch for that wave, keep updating that same branch through local verification, TEST handoff, follow-up fixes, and production handoff, and close it only after production delivery is complete. A new, unrelated request after that closeout starts a new wave and receives a new accurately named branch. Do not create side branches or rename/re-date the branch during one wave unless the user explicitly changes the branching instruction.

Every `glb_site` requirement branch must start from the latest `origin/glb_v3` and remain a pure requirement branch containing only the intended requirement commits and file diff. The branch name must identify the current requirement itself and must not be borrowed from whichever unrelated historical branch happens to be checked out locally. It must not carry environment suffixes such as `_test`, `_newtest`, `_prod`, or a second date/name created only for production. When the user says to update the existing/original branch, this means the single branch already assigned to the current requirement wave, never an older branch from another requirement. If no correctly named branch has yet been assigned to the current wave, state the proposed name before the first remote push rather than reusing an unrelated branch. Use that same production-based branch for local verification, TEST handoff, and production handoff unless the user explicitly requests another branch. Never base, merge, rebase, or reconcile the requirement branch onto `newtest`, and never import unrelated `newtest` commits merely to make the branch resemble the test environment. When the user asks to push TEST, push or update the pure Zack requirement branch; deployment-side integration into `newtest` is outside Codex unless the user explicitly asks Codex to perform that separate integration. If an integration conflict is discovered, report the overlap instead of polluting the requirement branch with other work.

After switching a repository between materially different branches, remove stale generated output before runtime verification. In Maven multi-module services, run an appropriate `clean` build before packaging; an ordinary `package` can retain deleted resources or classes under old `target` directories and produce a jar that does not represent the checked-out branch. Apply the same principle to stale frontend build caches when the served bundle disagrees with the active source or environment.

After a requirement is confirmed deployed to production, close out its repository state against the latest production baseline, stop obsolete task-started services, and remove completed feature/release branches and disposable worktrees once they have been checked for unique commits or uncommitted files. Long-lived environment branches such as `test` and `newtest` are not release residue and must not be deleted, but they are integration targets rather than the default source for the next requirement. A dirty worktree may be force-removed only when the user explicitly confirms that its contents are no longer needed.

Local verification resources must also be closed out. Stop task-started frontend dev servers, Java services, temporary Redis instances, and other long-running processes once verification is complete unless the user explicitly asks to keep them available. Remove generated build/dependency caches from disposable workspaces when they are no longer needed, but never stop a pre-existing local service or delete a workspace that has uncommitted or unverified unique changes.

In OMS release shorthand, the user's word "前端" means the public main-site frontend `glb_site` only. `glb_admin` is the OMS admin console, not the shorthand frontend. Unless the user explicitly says otherwise, release `glb_admin` as one of the three OMS direct-integration repositories, directly to the requested `test` or `new_master` target after the normal reconciliation checks.

In OMS scope shorthand, "OMS 后端" means `yanfa-oms` and `yanfa-feature-api`. It does not include `yanfa-ai-api` unless the user explicitly names AI API or asks for all backend repositories. `glb_admin` remains the OMS admin console and is not a backend repository.

For `glb_site` production delivery, never push directly to `glb_v3`. Fetch the latest `glb_v3` and update the same pure Zack requirement branch used for TEST, preserving only the intended frontend commits and file diff, then report the exact branch and commit for the user or release owner to merge. Do not rename the branch, append a production/test suffix, change its date merely because the environment changed, or create a second production-only branch unless the user explicitly requests it. A generic request such as "推生产", "生产分支", "和 glb_v3 对齐", or "按老规矩" does not authorize changing `glb_v3` itself. Direct `glb_v3` updates remain outside Codex unless the user explicitly overrides this rule and names the direct push in the same instruction.

Before the first `glb_site` push, prove that the requirement branch is descended from the intended `origin/glb_v3` baseline and that its branch-only commits and file diff belong only to the current requirement. After the branch has been published, repeat the commit/diff audit before every push but preserve all published SHAs: update from `glb_v3` with a normal merge and push fast-forward. If published history is found to contain `newtest` ancestry, unrelated commits, or another structural problem, do not silently rebuild or force-push it; report the exact ancestry and obtain coordinated approval for an exceptional repair.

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

## Authoritative Persistence Path Boundary

When legacy tables, replacement tables, compatibility writes, queue-state tables, archive tables, or similarly named schemas coexist, never infer the current business source of truth from a table name, an old DDL dump, a historical comment, or a previous requirement document.

Before adding or changing any application query, index, migration, cleanup SQL, or production verification against such data:

- Trace the active runtime path from the user-facing or scheduled entry point through the service, entity and Mapper to the table currently used for authoritative reads and terminal writes.
- Distinguish the business primary table from compatibility/double-write tables, retry/queue tables, detail tables and legacy tables. A table that is still written for compatibility is not automatically the source for statistics or product behavior.
- Verify the target environment's real table and index structure with read-only metadata queries when the change is environment-sensitive. Repository DDL files are supporting evidence, not proof of the deployed schema.
- Add a focused test or static contract that asserts the exact authoritative table name for the new query. Production SQL preflight, forward DDL, verification and rollback notes must all reference the same proven table.
- If code, deployed schema and documentation disagree, stop the release and resolve the ownership decision explicitly. Do not choose the table that merely makes the SQL execute.

## Git And Remote Branch Boundary

During active development and debugging, keep changes local by default. Do not push, merge, cherry-pick onto shared remote branches, or otherwise update remote branches unless the user explicitly confirms with instructions such as "推远端", "提 test", "合测试", or "发测试".

When the user asks to validate behavior first, run it locally and wait for confirmation before updating any shared branch.

Before pushing to a shared branch, do a release hygiene pass:

- Fetch the target remote branch before pushing. An unpublished local candidate may be rebased when its repository flow allows it, but a requirement branch that has already been pushed must preserve published SHAs and incorporate the production baseline or remote updates with a normal merge. Never use an ordinary `git pull` to reconcile a known rewritten remote branch.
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
- TEST acceptance and production promotion of one feature must use the same functional provider, adapter, API version, model identifier, request contract, response mapper, retry/fallback policy, and billing path. Environment-specific hosts and credentials may differ, but a provider or behavior switch may not. Any intentional TEST/production provider difference requires the user's explicit approval in the production-delivery instruction, a documented reason and rollback owner, and separate real-path acceptance evidence for the production route; otherwise it is a release blocker. Before handoff, compare the effective TEST and production artifacts/profile values field by field and run a non-mutating provider availability check in both environments. Where practical, add a build-time parity test so a later one-sided profile change fails CI. Never present TEST acceptance as production evidence for a provider path that TEST did not exercise.
- For backend logging changes, verify compatibility with the framework's logging bootstrap. In Spring Boot/RuoYi services, prefer `logback-spring.xml` under `src/main/resources` and let Spring Boot initialize Logback. Do not introduce raw Logback configuration patterns, duplicate logging config files, or direct `JoranConfigurator`/`LoggerContext` initialization without a clear reason and a compatibility check.
- Keep backend runtime logs lean. In hot paths such as feature-api generation, media upload/optimization, provider polling, scheduled scans, and batch loops, use `INFO` only for bounded lifecycle summaries and failures; put detailed request/response, per-item, per-poll, and diagnostic logs behind `DEBUG`. Never log base64, binary/media content, large JSON payloads, full provider responses, tokens, secrets, or repeated loop output. Before release, scan the diff for temporary or noisy logs and remove, demote, or truncate them.
- For deployments that depend on static frontend bundles, verify the deployed HTML references the newly built asset hash or otherwise prove the latest route/page exists in the served bundle.
- Treat "pushed to git" and "running in the environment" as separate facts. After a release symptom, verify the deployed commit/bundle/profile and the live database/config before concluding that code or data is correct.
- If the feature depends on durable data such as model registry rows, menu/action permission rows, system prompt rows, config rows, or provider adapter rows, list those data changes separately from schema. A schema-only handoff is not sufficient unless the durable data is already verified in the target environment or the remaining behavior impact is explicitly called out.
- Before removing or renaming an adapter, provider code, enum value, permission code, config key, or other value referenced by durable data, run a read-only query against the target environment for every existing reference. Treat the code change and its durable-data migration as one compatibility unit: do not hand off a deployment order that can leave production rows pointing at code that no longer exists.
- After test validation and before production handoff, always prepare a test-to-production SQL handoff or an explicit no-database-change note. The handoff must separate schema, durable configuration/seed data, verification queries, and rollback notes, and must exclude test runtime records.

## Local And Shared Service Routing

Before verifying any local OMS frontend behavior, explicitly confirm which backend the frontend is calling. Do not assume `localhost:8000`, `localhost:3001`, or any other local URL means the page is calling a local backend.

### Local Acceptance Readiness Gate

Local acceptance is an end-to-end handoff, not merely a running frontend. Before asking the user to validate a local page, Codex must make the complete acceptance path ready and keep it ready for the user's acceptance window:

- For an explicitly isolated requirement, confirm the absolute frontend and backend repository paths, branches, `HEAD`s, and started artifact paths before inspecting ports. Process command lines and working directories must point back to those repositories. A listener started from the primary checkout is the wrong service even when its port, API response, or branch name looks correct.
- Inspect every required port and process owner first. Preserve services that predate the task; when a port is occupied, choose a task-specific alternate port through process-level configuration instead of changing committed defaults or asking the user to stop another project.
- Start and verify dependencies in order: backend and data dependencies first, frontend second. The gate requires backend health, required database/cache health, CORS or same-origin routing, one representative protected API, and the frontend's effective API base to be proven before handoff.
- When a local backend connects to a shared TEST database or cache, disable every unrelated scheduler, queue consumer, recovery worker, and batch processor through supported runtime switches; where a required consumer cannot be disabled, give it an isolated task-local queue key. Verify startup logs prove those background paths cannot mutate shared data. The user's explicitly approved acceptance action must be the only expected shared-environment write.
- Do not leave a half-running acceptance environment. If the page needs a local backend, a state where the frontend is running but that backend is stopped is not acceptance-ready, even if static UI checks pass.
- Make authentication ready without making the user solve local infrastructure. Validate an existing session when one is already available; otherwise use an explicitly provided or locally approved TEST token through the application's standard `newToken` path, or run the complete local authentication/gateway path with the approved TEST development verification mechanism. Interactive Google/Apple login behind Cloudflare is a last resort, not the default local handoff. Never read browser cookies or storage to extract credentials, and never commit or report tokens or verification bypass values.
- Refresh the exact browser tab the user will inspect after the final rebuild or restart. Prove that it loads the latest bundle and uses the intended route; validation performed only in a separate automation tab does not make a stale user tab ready.
- Keep task-started services alive and healthy during the agreed acceptance window. After acceptance is finished, stop only task-started resources and clean temporary auth, gateway, port, and environment overrides.

If Cloudflare, stale authentication, a stopped backend, a wrong port, or an old bundle blocks local acceptance, Codex owns that blocker until the supported local path is restored. Do not send the user into repeated retries or external verification pages before this readiness gate passes.

The public-site environment mapping is fixed and must not be inferred from wording such as “线上” or from whichever browser tab is open. Effective 2026-08-21, the `newtest` public API gateway is same-origin with the TEST site:

- TEST: site `https://tw.broly.ai`, frontend profile `newtest`, public/API base `https://tw.broly.ai`.
- TEST OMS public base: `https://toms.broly.ai/oms-api/`.
- TEST Features API base: `https://tw.broly.ai/features-api`.
- `https://toms.broly.ai` is both the TEST Admin page origin and the canonical TEST OMS API origin. Public-site and peer-service OMS calls must use its `/oms-api/` prefix; they must not infer an OMS route from the `tw.broly.ai` main-site API base.
- `testtapi2.broly.ai` is retired and must not be used by newtest source, build, deployment, or verification configuration. Earlier release notes may mention it only as historical evidence.
- Production: site `https://www.glbgpt.com`, frontend profile `newprod`/`production`, API base `https://api2.glbgpt.com`.

`glb_site` has two distinct TEST lanes; `test` and `newtest` are not interchangeable Git aliases. The lane must be selected from the site/profile/API tuple before any release action:

- `test` lane: Git `test`, `.env.test`, site `https://test2026.glbgpt.com`, API bases `https://api2-test.glbgpt.com` / `https://api3-test.glbgpt.com`.
- `newtest` lane: Git `newtest`, `.env.newtest`, site `https://tw.broly.ai`, public/API base `https://tw.broly.ai`, OMS base `https://toms.broly.ai/oms-api/`.

A merge or deployment to one lane does not update the other. For the current TEST site `tw.broly.ai`, the `newtest` lane is the relevant integration target; for `test2026.glbgpt.com`, use `test`. A plain request saying “测试” is not enough to choose between them. Keep the public-site branch-handoff rule: push the pure Zack requirement branch first and only integrate an environment branch when the user explicitly names that target or the environment owner performs the integration.

Never classify `tw.broly.ai` as production. A current `newtest` bundle on `tw.broly.ai` must use the same-origin TEST gateway and `/oms-api/` route; any `testtapi2.broly.ai` reference in current source, build output, deployment input, or runtime is a release blocker.

Before a TEST handoff, build a resolved routing matrix from the release candidate and the effective runtime/deployment inputs, not from remembered defaults. At minimum it must name the frontend profile and public/server API bases; backend repository, commit, artifact and active profile; database and cache targets; peer-service and provider base URLs; provider model/feature switch; and the source of each required credential without printing its value. Prove required credentials and provider routes with a bounded non-secret runtime check where supported. “The YAML contains a key”, “the code can read an environment variable”, and “the local request worked” are not proof that TEST will receive the correct value. A requirement route that still resolves to a local host, any production host in an unapproved TEST route, a missing credential source, or an artifact from the wrong checkout blocks the push or deployment handoff. Unrelated local literals inherited unchanged from the production baseline must be identified separately, but they do not justify or conceal an incorrect route for the current requirement.

For `glb_admin`, check the effective `API_BASE_URL` before testing:

- Local frontend + local backend verification must run with `API_BASE_URL=http://localhost:8085`.
- A local Admin acceptance page at `http://localhost:8000` is valid only after browser network evidence or the compiled runtime configuration proves its actual API base is `http://localhost:8085`. The page URL alone is never evidence of the backend environment.
- `https://toms.broly.ai` is the OMS TEST Admin surface and must call the TEST OMS API. Do not present a localhost page that calls the TEST API as a local end-to-end result, and do not mix its evidence with TEST deployment verification.
- The shared TEST Jenkins job currently builds `glb_admin/Dockerfile.dev`; despite that filename, its runtime command must select the `test` Umi environment (for example `npm run start:test`), never the `dev` environment. Before every Admin TEST push or deployment, build the same Docker input and scan the effective bundle for `localhost`, `127.0.0.1`, retired TEST hosts, and the canonical `https://toms.broly.ai` OMS API origin. A correct source default in `config/env.ts` is not sufficient when the Docker command selects another environment.
- Before every Admin login retry after a frontend/backend restart, route switch, or failed attempt, click the captcha image to obtain a fresh image and UUID, then submit that new challenge. Before blaming the account, captcha, permissions, or business code, first prove the effective API base and confirm that the login request reached the intended backend.
- Test environment verification must use the test frontend/domain and the test API endpoint, not a local frontend accidentally pointed at a remote endpoint unless that mixed route is the explicit, recorded goal.
- If `config/env.ts` defaults `dev.apiBaseUrl` to a remote endpoint, starting `localhost:8000` without overriding `API_BASE_URL` is not a valid local backend test.
- Do not reuse a frontend dev server left running by an earlier requirement without verifying its start time, source checkout, and compiled API base URL. Restart it after changing branches or environment variables, and prove the served bundle contains the intended local/test API base before asking the user to log in or validate behavior.
- For `glb_site` or generated public pages, check the effective public API variables before testing. In particular, Features Page Factory generation uses `NEXT_PUBLIC_FEATURES_API_URL`: local end-to-end tests may point this to a local `features-api`, test deployment should point to the test `features-api` base URL, and production deployment should point to the production `features-api` base URL.
- For backend services, verify the active Spring/profile or runtime mode as well as the YAML being edited. A value present in `application-newtest.yml`, `application-newprod.yml`, or a deployment YAML does not prove the running container is using that profile or receiving that environment variable.
- Treat a database or cache endpoint as an atomic connection tuple. When a local service overrides a TEST/production Redis or database host, explicitly override and verify the matching port, username/password, TLS/SSL mode, database index/schema, and pool/client settings together; changing only the host can leave remote credentials attached to a local service and create misleading authentication or business failures.
- Before judging a backend fix from browser behavior, prove the backend received the request by checking the target service logs or an equivalent trace.
- When switching between local, DEV, and test services, state the active frontend URL, backend API base URL, backend process or deployment target, and database environment before asking the user to validate.
- For UI or end-to-end workflow changes, use the in-app browser yourself for a real regression pass before asking the user to retry. Click through the main path, inspect the actual user-facing error or success state, and only then summarize what was verified.

## Verification

Before final delivery, run appropriate tests or local checks when feasible. Report what was verified, what could not be verified, and any remaining production risk or follow-up recommendation.

If automated verification is not feasible, provide a clear manual verification plan that a non-developer can understand.
