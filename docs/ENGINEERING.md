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

In OMS shorthand, "前端" means only `glb_site`, the public main-site frontend. `glb_admin` is the OMS admin console and must not be grouped under "frontend branch" rules. Unless the user explicitly says otherwise, release `glb_admin` directly to the requested admin/backend target branch, normally `master`.

For sequential development, start each new requirement from the latest deployed production branch in the primary checkout unless the user explicitly names another baseline. For `glb_site`, the normal production integration baseline is `origin/glb_v3`; for backend/admin repositories, verify the current production deployment branch from the latest release context before editing. Do not infer the baseline from whichever branch the primary checkout happened to retain. After production is confirmed, leave or return the primary checkout to the current production baseline and clean completed temporary branches/worktrees after verifying that no needed work remains.

Backend/admin TEST branches are integration targets. When delivering to `test`, reconcile the production-based candidate with the existing target branch instead of resetting either side or demanding complete equality. Bring forward production changes that TEST is missing so direct-to-production fixes are recovered in the next TEST integration, and retain code that exists only in TEST. Production-absent TEST work is not cleanup scope and should be ignored unless it conflicts with the current requirement. Resolve overlapping changes by behavior and contract, not by taking an entire file from one branch; preserve the current requirement, TEST environment routing/configuration, and all existing target-branch key values.

`glb_site` does not use that reconciliation model. Create exactly one pure Zack requirement branch from the latest `origin/glb_v3`, validate locally on that source baseline, and use the same branch for TEST and production handoff. The branch name is requirement-scoped and must not include `_test`, `_newtest`, `_prod`, or another environment suffix; do not rename or re-date it during promotion. Its ancestry, commits, and diff must contain only the current requirement. Do not merge or rebase `newtest` into it, do not copy unrelated test work into it, and do not create separate TEST and production branches unless the user explicitly requests that split. Test-environment integration is a deployment concern outside the requirement branch.

Branch switches must also clear generated artifacts that can outlive source files. Use a clean Maven reactor build before running a backend jar from a different baseline, and clear/rebuild stale frontend output when necessary. Do not accept a successful incremental package as proof that the artifact matches the current branch if old `target`, `dist`, or framework cache content can still be included.

## Data First

For feature work, define the data shape before implementing business logic. This includes database tables, JSON payloads, public responses, AI operation plans, and frontend state.

If the data structure is unclear, write the uncertainty into the requirement spec and ask before coding.

## Third-Party Provider Contracts

Model third-party integrations at the provider endpoint or adapter boundary first. When one provider documents a unified request contract for multiple models, use that contract consistently across the adapter. Do not infer a model-specific request shape merely because one model was the first successful probe.

- Treat provider documentation and confirmed endpoint-level examples as the default contract. Add a model-specific exception only when model-specific documentation or a controlled direct probe proves it is required.
- Keep request fields semantic and contract-based, such as aspect ratio, resolution tier, duration, and reference-media list. Observed output dimensions, file sizes, or fallback results are verification evidence, not request parameters.
- Resolve product-only values such as `auto` before submission when the provider requires a fixed enum or ignores the virtual value. Keep that resolution deterministic and test it separately from provider behavior.
- Verify at least one ordinary model through the shared contract and every claimed exception. Record the sanitized submitted field names, terminal provider status, and result metadata needed to prove the contract, without logging keys or large responses.
- Keep credential routing separate from payload routing. Different keys for different models do not by themselves justify different request-body formats.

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

Separate durable feature data from runtime usage data. Do not copy test logs, request records, debug rows, temporary examples, or one-off operator experiments into production SQL.

Schema and durable data are separate release tracks. A feature can need both `CREATE/ALTER TABLE` and stable data rows such as menu/action permissions, model registry rows, provider adapter rows, system prompt rows, config rows, or seed options. If the user asks for "schema only", explicitly state which durable data is excluded and what behavior will remain blocked until that data is applied.

Before production handoff, verify the exact database and schema that own each required table with a read-only metadata query when there is any ambiguity. A database host, service name, application profile, or historical connection note does not prove which schema contains the live table.

When application code removes or renames an adapter, provider implementation, enum value, permission code, config key, or other value stored in durable rows, query the target environment for existing references before release. The code and durable-data migration must be compatible in both deployment orders or be released atomically with an explicit order and rollback plan.

## Logging

For RuoYi/Spring Boot services, keep logging compatible with Spring Boot's bootstrap path.

- Prefer `logback-spring.xml` under module resources.
- Avoid duplicate Logback config files.
- Avoid direct `JoranConfigurator` or `LoggerContext` initialization unless the existing project already uses it.
- After logging changes, verify packaged startup logs and confirm useful application logs are visible.

Keep runtime logs clear and low-volume. Logs should help operations identify the request, state, failure, and duration without turning normal traffic into an IO load problem.

- Use `INFO` for bounded lifecycle events: service startup, config summary without secrets, one operation summary, important state transitions, and failures that need operator attention.
- Use `DEBUG` for detailed diagnostics: provider payload snippets, retry decisions, polling details, per-item batch progress, file/media optimization commands, and parsed intermediate structures.
- Avoid log lines inside tight loops, provider polling loops, scheduled scans, file conversion loops, or per-row batch operations unless they are debug-gated, sampled, or summarized.
- Never log base64, binary/media content, full generated text, full third-party responses, large JSON payloads, access tokens, API keys, cookies, authorization headers, database credentials, or personally sensitive data.
- When wrapping external tools such as ffmpeg, ffprobe, or provider SDKs, capture detailed output only on failure and truncate it to a readable size.
- Prefer one concise success/failure line with stable context such as request ID, task ID, model ID, path, status, duration, and a short error reason.
- Before release, scan the diff for temporary logging such as `System.out`, `printStackTrace`, broad `log.info` payload dumps, debug traces left at `INFO`/`WARN`, and repeated logs in hot paths.

## Runtime Configuration

Environment-specific values belong in profiles, environment variables, deployment templates, or secret injection, not hard-coded code.

### Preserve Existing Target-Branch Keys

Existing plaintext runtime keys in a target branch are part of that environment's current deployment baseline. Do not remove, blank, redact, replace with placeholders, or convert them to environment-variable-only configuration during an unrelated requirement. Whether the storage design should later be improved is a separate decision; silently changing it during branch alignment can make the deployed service lose required credentials.

Apply these release rules:

- A secret scan distinguishes newly introduced credentials from credentials already present in the target branch. It may block accidental additions, but it must not rewrite the existing baseline.
- When rebasing, cherry-picking, or resolving conflicts onto `test`, `master`, `main`, `newtest`, `new_master`, or another shared target, preserve that target branch's existing key values unless the user explicitly asks to change them.
- If the requirement does not include runtime configuration, compare key-bearing YAML, profile, properties, and deployment-template files before and after the candidate commit. They should be byte-identical or absent from the diff.
- If the requirement does change a key or injection method, state the exact repository, file, profile/container, variable, environment, and deployment impact before editing.
- Raise security or maintainability concerns separately. Do not perform an unsolicited credential migration as release hygiene.

Before release, check:

- Code reads the variable.
- Deployment exposes the variable.
- Runtime is using the intended profile, endpoint, and database.
- Frontend build-time public variables point to the intended service for that environment.
- Backend cross-service base URLs point to the intended peer environment.

Test and production values must be reviewed separately.
For each environment, write down the exact profile and service route before handoff. For example, a Features Page Factory release must separately confirm the `glb_site` public features API base URL, the `features-api` active profile, the OMS base URL used by `features-api`, and provider key variable names for test and production.

### Cross-Environment Routing Is A Release Blocker

Treat each environment's effective configuration as one routing contract, not as unrelated lines that can be spot-checked. Unless the architecture explicitly requires and documents a cross-environment dependency, a TEST build must use TEST services and data throughout, and a production build must use production services and data throughout.

Before every TEST or production handoff:

- Build a small routing matrix covering browser/public API variables, server-only SSR variables, sitemap and server data-source URLs, backend peer-service routes, active profiles, databases, caches, and provider endpoints.
- Resolve and inspect every variable actually consumed by the build or runtime. Check public variables such as `NEXT_PUBLIC_*` and non-public server variables separately; a correct public API URL does not validate a server-only OMS/API URL in the same file.
- Compare hostnames to the target environment. A TEST configuration containing an unapproved production service hostname, or a production configuration containing an unapproved TEST hostname, blocks the release until corrected.
- Verify the effective built application, container, or runtime profile, not only the source `.env` or YAML file. SSR routes and sitemap generation must be exercised because they can use different variables from browser requests.
- Record any intentional cross-environment dependency, its owner, reason, and acceptance evidence in the requirement release notes. An undocumented mismatch must be treated as a configuration defect, not a fallback.

## Environment Switching And Temporary Verification

Before testing or debugging across local, test, and production, write down the active route in the requirement notes or final handoff:

- Frontend URL and deployed/static bundle version when relevant.
- API base URL actually used by the browser or client.
- Backend repository, branch/commit, service/container, and Spring/profile/runtime mode.
- Database environment and whether the operation is read-only or mutating.
- Runtime variables, provider keys, feature flags, and public origins that affect the flow.

Do not infer the active environment from a page URL alone. A local frontend can call a test API, a test API can point at a different database, and a deployed service can run a profile different from the YAML file being inspected. When behavior is surprising, prove the live request path with browser network details, service logs, or a read-only runtime check before changing code or data.

For frontend-to-backend flows, record the full request route, not only the page URL. A `glb_site` page can be served from localhost, test, or production while its `NEXT_PUBLIC_FEATURES_API_URL` points somewhere else. A `features-api` container can also read `newtest` or `newprod` profile values differently from a Kubernetes or Docker YAML template. Treat these as separate facts and verify both.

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

## Verification

Run checks that match the risk:

- Compile/build for backend and frontend code.
- Browser verification for user-facing or admin UI.
- API smoke tests for changed endpoints.
- Database queries for menu, permission, config, or migration changes.
- Runtime/deployment log checks for profile, Docker, logging, or provider changes.

Report what was verified, what was not verified, and what risk remains.

For production incidents or post-release symptoms, verify live state before theorizing:

- The deployed commit or static bundle, not only the repository's latest commit.
- The active profile and runtime variables, not only the YAML file in source.
- The production database rows and column definitions, not only test database assumptions or old SQL files.
- The public API response that the browser or downstream service is actually consuming.

## Release Hygiene

Before pushing or handing off:

- Fetch and incorporate the target remote branch when pushing shared branches.
- Check each affected repository's status.
- Compare each affected repository against its target branch. A clean worktree only proves there are no local edits; it does not prove the target branch already contains the requirement.
- When the release source is a test branch but production target is `master`/`main`, cherry-pick or copy only the intended requirement files. Do not merge the whole test branch when it contains unrelated features.
- A `glb_site` requirement branch must be audited against `origin/glb_v3` before every push. If `git log` or `git diff` shows `newtest` ancestry, merges, or unrelated commits, rebuild the same branch from the latest production baseline and replay only intended commits. Reuse that pure branch across TEST and production handoff. Use a hash-pinned `--force-with-lease` only when the remote requirement branch must be rewritten.
- Review the actual diff for secrets, local URLs, test data, debug code, and environment switches.
- Review staged and unstaged diffs separately. If files were copied from another branch with `git checkout <branch> -- <file>`, they may be staged already.
- Confirm static frontend bundles deployed to the target environment include the new route/page.
- Include SQL, permission matrix, runtime variables, rollback notes, and manual steps in `release.md`.

Before starting the next requirement after a production release:

- Fetch the latest production integration branch and compare it with the current checkout before editing.
- Preserve and deliberately transplant any valid uncommitted work; never reset it away merely to change baselines.
- Remove obsolete dated release branches and worktrees only after checking for unique commits and dirty files. Keep shared `test`/`newtest` branches as integration targets, not as the next requirement's automatic baseline.
- Restart local frontend and backend services from the selected baseline. Verify the served frontend bundle's effective API base URL, not only the shell environment that launched the process.

For multi-repository releases, include a release matrix with repository, target branch, source commit, pushed commit, deployment status, database changes, and remaining manual steps. Do not summarize "all repos are done" until each row is verified.

For production releases, include the database handoff by default. Even when the user does not ask for SQL explicitly, prepare either a test-to-production SQL file or a clear "no database change required" note in the requirement release materials.

## Production SQL Handoff

Production SQL must be assembled from durable feature requirements, not copied blindly from test data.

Before preparing production SQL:

- Compare the expected production schema/base data with the test assumptions.
- List every durable item needed by the feature: schema, menu/action permissions, model/robot/agent registry rows, system prompts, config rows, scheduled-job config, and seed data.
- Exclude runtime usage data: test users, balances, request records, logs, invite attempts, temporary predictions, debug rows, and one-off fixes.
- Query production before adding compatibility DDL such as optional `ALTER TABLE`. If production already has the target structure, move the DDL to an optional note instead of executing it as part of the main script.
- Include verification queries that prove the inserted or updated records are present and internally consistent.
- Include rollback SQL where practical, or explicitly explain why rollback must be manual.

When IDs differ by environment, do not rely on a test ID as a universal constant. Resolve the target record by stable keys where possible, or document the exact production ID source and verification query.

For any feature that was validated in the test database and is moving to production, the default handoff must include:

- Schema DDL required by the production code path, or a verified statement that the production schema already matches.
- Durable data changes such as menu/action permissions, model registry rows, benchmark/config rows, system prompts, scheduled job definitions, or stable seed pages.
- Verification queries that operations can run after applying the script.
- Rollback SQL where practical.
- An explicit exclusion note for runtime/test data that must not be copied, such as upload history, generation records, user balances, request logs, temporary smoke pages, and one-off operator experiments.
