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

**Do not invent branches.** For ordinary sequential work, stay in the existing repository directory on its existing branch. Do not create a new local branch, worktree, duplicated checkout, or "safety copy" merely to pull latest code, test something, preserve a commit, keep a change isolated, or align with production. Phrases like "拉到本地"、"本地验证"、"从最新代码开始"、"和生产对齐" mean *update and use the existing checkout* — they do not authorize a new branch. Create one only when the user explicitly asks, or at the release stage when the user has explicitly asked for a release/handoff branch; when you do, state the repository, branch name, the base it was cut from, the reason, and when it should be cleaned up. Creating branches unasked reads as "you pushed something to my production branch" even when it is technically a separate ref — the user cannot see the difference from a notification, and the alarm it causes is itself the cost.

**A generic release instruction is not authorization to touch the production branch itself.** "推生产"、"发生产"、"和 glb_v3 对齐"、"按老规矩" mean: prepare the change on a separate branch cut from the current production baseline, and report the exact branch and commit for the user or release owner to merge. Never push directly to `glb_v3`, `new_master`, `master`, or any other live production branch unless the user names that direct push in the same instruction.

**A branch previously used for TEST is not automatically a valid production candidate.** Before proposing a dated/shared test branch (e.g. `20260706_zack_...`) as the production source, compare its ancestry and file diff against the current production branch. If it carries merges from a test integration line or other engineers' unrelated in-flight work, do not offer it — rebuild from the production baseline and replay only this requirement's commits.

**Treat existing plaintext runtime keys in the target branch as protected baseline.** During an unrelated requirement, do not delete, blank, redact, replace with placeholders, or migrate-to-env-var any credential that already exists in the target branch, and keep the target branch's values when resolving rebase/cherry-pick conflicts on config files. A secret scan may block *newly introduced* secrets; it is not license to rewrite the deployed baseline. Raise security concerns as a separate recommendation instead of silently changing runtime config — a "cleanup" here can make the deployed service lose credentials it needs.

Before pushing to a shared branch, do a release hygiene pass:

- Fetch the target remote branch and rebase or otherwise incorporate remote changes before pushing, unless the user explicitly asks for a different git flow.
- Check each affected repository's `git status` and push only repositories that actually contain intended changes. A clean worktree only proves there are no local edits — it does not prove the target branch already contains the requirement. Before saying a repository does not need to be pushed, compare the intended source branch/commit against the target remote branch with `git log`, `git diff --name-status`, or an equivalent check.
- Review both staged and unstaged diffs, not only the whole repository, for local-only URLs, temporary debug code, test data, plaintext secrets, and accidental environment switches. Commands such as `git checkout <branch> -- <file>` stage changes directly; a plain `git diff` can miss them.
- When the release source is a broader branch (e.g. a shared `test` branch) but the target is narrower (e.g. a feature branch, or production), cherry-pick or otherwise carry over only the intended requirement's commits/files. Do not merge or push the whole source branch when it contains unrelated work.
- Never assume a shared test/integration branch name (e.g. one containing "test" or a project codename) is the real production branch just because it has been the release target so far. Before writing a production handoff, verify the actual production branch by checking real merge/PR activity from other engineers (`git log --oneline <branch> -10`, `git ls-remote`) — a branch other people are not actually merging into is not production, no matter what it is named. If unsure, ask the user rather than guessing from a branch name pattern.
- For a production handoff, do not stop at telling operations "merge branch X into branch Y" in a document — actually prepare the merge yourself: branch off the current real production branch, merge or cherry-pick in only the requirement's clean commit range, resolve any conflicts (verify each hunk against both sides' intent, not just take one side), rebuild/typecheck, and push the resulting branch for review. A written instruction to reconcile two diverged branches is not equivalent to a verified, buildable branch — the former still leaves real integration risk for whoever executes it blind.
- When resolving merge conflicts in structured data files (JSON/YAML), never reconstruct a whole file from the two diverging blobs (`git show :2:<path>` / `:3:<path>`) and hand-splice or re-merge them — that discards any content git already auto-merged successfully elsewhere in the same file (e.g. a translation key added inside an object that itself did not conflict), which does not show up in the conflict markers and is easy to silently lose. Restore the true conflict state first with `git checkout --conflict=merge -- <path>`, then resolve only the marked hunk in place (or, for programmatic resolution, do a proper recursive three-way merge over parsed base/ours/theirs objects — not a two-way splice of ours+theirs). Verify the specific keys/values from both sides are present in the final result, not just that the file parses.
- For multi-repository releases, track a simple release matrix: repository, target branch, source branch/commit, whether it has intended changes vs. target, whether it was pushed, whether it was deployed, and what remains manual. Do not summarize "all repos are done" until each row is actually verified — see `docs/templates/release-note.md`.
- Restore local development configuration such as localhost API endpoints before committing, unless the requirement explicitly asks to commit that configuration.
- For multi-module projects, verify that the build or runtime path used for local testing matches the way the service is actually packaged or deployed.
- After switching a repository between materially different branches, clear generated output before trusting a runtime check. An incremental `package` can silently retain classes/resources from the previous branch under `target/` (and stale frontend build caches behave the same way), producing an artifact that does not represent the checked-out source. Use a `clean` build, and treat "it built and started" as proof only after the artifact was rebuilt from the current branch.
- **A green local build does not mean CI will pass.** Local toolchains are usually newer than the project's declared language level, so APIs above that level compile locally and fail in CI (real case: `String.isBlank()`, `List.of()`, `Stream.toList()` are Java 9/11+, while every `pom.xml` in `yanfa-ai-api` declares `maven.compiler.source/target = 1.8`). Before pushing backend code, check the project's declared language level and confirm the new code stays inside it — do not rely on the local compiler as the gate.
- For Docker/runtime configuration, keep the handoff simple and service-specific: name the exact repository, container, YAML or deployment template, environment variable names, and which variables are secrets. Do not mix variables from a previous requirement into the new feature's instructions.
- Before handing deployment instructions to operations, verify that every required runtime environment variable is supported by application configuration and also has a matching placeholder or env entry in the deployment template used by that service.
- For every release, explicitly separate test variables from production variables. Check profile names, API domains, database targets, cross-service base URLs, provider base URLs, and secret env names for each environment. Do not treat "the code can read this variable" as proof that the running test or production container actually has the right value.
- For backend logging changes, verify compatibility with the framework's logging bootstrap. In Spring Boot/RuoYi services, prefer `logback-spring.xml` under `src/main/resources` and let Spring Boot initialize Logback. Do not introduce raw Logback configuration patterns, duplicate logging config files, or direct `JoranConfigurator`/`LoggerContext` initialization without a clear reason and a compatibility check. Keep runtime logs lean — bounded lifecycle/failure summaries at `INFO`, per-item/per-poll/diagnostic detail behind `DEBUG`, never base64/binary/full third-party payloads/tokens/secrets, and scan the diff for `System.out`/`printStackTrace`/leftover debug dumps before release (full detail in `docs/ENGINEERING.md` § Logging).
- For deployments that depend on static frontend bundles, verify the deployed HTML references the newly built asset hash or otherwise prove the latest route/page exists in the served bundle.
- Treat "pushed to git" and "running in the environment" as separate facts. After a release or a reported symptom, verify the actually-deployed commit/bundle/profile and the live database/config before concluding that code or data is correct — do not infer deployment state from the repository's latest commit alone.
- If the feature depends on durable data such as registry rows (agent/model/robot tables), menu/action permission rows, system prompt rows, config rows, or provider adapter rows, list those data changes separately from schema in the handoff. A schema-only handoff is not sufficient unless the durable data is already verified present in the target environment.
- After test validation and before production handoff, prepare a test-to-production SQL/data handoff by default — required even if the user did not explicitly ask for it this turn. If no production change is needed, write that conclusion down with the verification basis instead of leaving the section blank.
- Hand operations **one** file per purpose. If part of a change was already applied by the user or ops (e.g. rows created through an admin console), remove those statements from the SQL rather than leaving them in as idempotent no-ops and explaining that they will be skipped — "just add what is missing" means exclude what is done, not annotate it. Splitting one delivery into several near-duplicate files is noise, not thoroughness.
- Before removing or renaming anything referenced by durable rows (adapter/provider name, enum value, model or permission code, config key), query the target environment for existing references first. Code change and durable-data migration are one compatibility unit: never hand off a deployment order that can leave production rows pointing at code that no longer exists.

## Local And Shared Service Routing

Before verifying any local OMS frontend behavior, explicitly confirm which backend the frontend is calling. Do not assume `localhost:8000` means local backend.

For `glb_admin`, check the effective `API_BASE_URL` before testing:

- Local frontend + local backend verification must run with `API_BASE_URL=http://localhost:8085`.
- Test environment verification must use the test frontend/domain and the test API endpoint, not a local frontend accidentally pointed at `tapi2` unless that is the explicit goal.
- If `config/env.ts` defaults `dev.apiBaseUrl` to a remote endpoint, starting `localhost:8000` without overriding `API_BASE_URL` is not a valid local backend test.
- Before judging a backend fix from browser behavior, prove the backend received the request by checking the target service logs or an equivalent trace.
- When switching between local, DEV, and test services, state the active frontend URL, backend API base URL, backend process or deployment target, and database environment before asking the user to validate.
- For UI or end-to-end workflow changes, use the in-app browser yourself for a real regression pass before asking the user to retry. Click through the main path, inspect the actual user-facing error or success state, and only then summarize what was verified.
- Do not reuse a dev server left running by earlier work without checking what it is actually serving. After changing branches, environment variables, or locale/config files, restart it and confirm the served bundle reflects the current source before drawing any conclusion — a stale process will happily render the previous branch's code, and the resulting "verified" claim is false. (Real case: locale keys existed on disk but the running Next.js dev server kept reporting `MISSING_MESSAGE` until restarted.)

## Service Run Location And Cutover

- Run dev/test services only from the workflow-resident repository copy under `workflow/`. Do not run a service from, or make it depend on, a scattered working copy outside `workflow/` (for example a non-git checkout under another path, or a copy that only exists outside the workspace). A service started from outside the workspace is workspace debt, the same as code stored outside it.
- Keep the workflow copy self-contained. Do not make a workflow service depend on an external path: do not symlink `node_modules`, `.env*`, or build output to a copy outside `workflow/`. Install dependencies in place (use `--legacy-peer-deps` when the project's peer ranges require it).
- Before switching a running service onto a different copy (cutover), do a full-tree comparison against the copy currently serving traffic — config files (`.env*`), every modified tracked file, and untracked modules — not a spot-check of a few files. Verify faithfulness first, then stop the old process and start the new one. Never assume a working copy equals "clean baseline + my feature".
- A working copy that holds other contributors' uncommitted work is not a disposable duplicate. Before deleting or repointing it, identify which files are unrelated to the current requirement and leave those alone; migrate only what belongs to the requirement.
- When stopping/starting a service by process search, do not match on a string that your own command line also contains (it will self-match the running shell). Resolve the real process via the listening port (`ss -ltnp`) or an exact-name match.
- Close out after a release is confirmed deployed: return the primary checkouts to the branch the next requirement should start from, and delete finished release/handoff branches and disposable worktrees — but only after checking each for unique commits and uncommitted files. Long-lived environment branches (production and shared test/integration lines) are never release residue. Never force-remove a dirty worktree without explicit confirmation that its contents are disposable.

## Environment Identity Verification

A credential, hostname, service name, application profile, or an earlier note saying "this is production" does **not** prove which instance/schema is actually serving live traffic right now. Infrastructure gets migrated without the agent being told, and a decommissioned instance usually stays reachable with the same credentials and the same database name — it just silently stops receiving new data. A stale instance and the live one are indistinguishable from inside a single query.

This caused a real incident: a credential labelled "production read-only" was used for days to report "current production state". After the ops team migrated the RDS instance, that endpoint became a frozen pre-migration snapshot, so every reported fact (who accepted which bounty, which tables existed) was confidently wrong. It was only caught when the user insisted the UI disagreed.

Before treating any datastore as authoritative for a "what is happening in production right now" question:

- Cross-validate through an **independent channel**, not a second query on the same connection. Call the real deployed API with a real token, or use a fact whose ground truth is known from outside the database (something the user just did, a row the running service must have written seconds ago), and confirm the datastore reflects it. Two reads over the same connection only prove the connection is consistent with itself.
- Treat any disagreement between the datastore and the live application as an **instance-identity problem first**, not a caching/display bug. Do not explain it away before proving both are the same instance.
- If a record that the live system demonstrably has (a task, a user, a payment) cannot be found through the credential, stop and report that the credential is pointing somewhere else. Do not narrate around the missing row.
- State which environment and which endpoint a claim came from whenever reporting live state, so a wrong endpoint is visible in the report rather than buried.
- When credentials are rotated or an environment is migrated, update `CREDENTIALS.md` and explicitly mark the superseded endpoint as dead. Leaving a reachable-but-dead endpoint documented as valid is a trap for the next session.

The same rule applies to schema-level ambiguity: verify with a read-only metadata query which database/schema actually owns a table before writing production SQL against it.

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
