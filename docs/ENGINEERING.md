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

When the user does explicitly request an isolated workspace, that workspace becomes the requirement's exclusive code and artifact root and overrides the ordinary primary-checkout rule until closeout. Perform source inspection, edits, builds, tests, local service startup, debugging, packaging, release checks, commits, and pushes only from the recorded isolated repositories. Never substitute a primary-checkout jar, `.next` directory, container context, or running process. Before each build/start/release step, verify and record the absolute repository path, branch, `HEAD`, and exact artifact path; stop if the artifact or process cannot be traced to that tuple.

In OMS shorthand, "前端" means only `glb_site`, the public main-site frontend. `glb_admin` is the OMS admin console and must not be grouped under "frontend branch" rules. Unless the user explicitly says otherwise, release `glb_admin` directly to the requested admin/backend target branch, normally `new_master` for production.

For sequential development, start each new requirement from the latest deployed production branch in the primary checkout unless the user explicitly names another baseline. For `glb_site`, the normal production integration baseline is `origin/glb_v3`; for backend/admin repositories, verify the current production deployment branch from the latest release context before editing. Do not infer the baseline from whichever branch the primary checkout happened to retain. After production is confirmed, leave or return the primary checkout to the current production baseline and clean completed temporary branches/worktrees after verifying that no needed work remains.

Backend/admin TEST branches are integration targets. When delivering to `test`, reconcile the production-based candidate with the existing target branch instead of resetting either side or demanding complete equality. Bring forward production changes that TEST is missing so direct-to-production fixes are recovered in the next TEST integration, and retain code that exists only in TEST. Production-absent TEST work is not cleanup scope and should be ignored unless it conflicts with the current requirement. Resolve overlapping changes by behavior and contract, not by taking an entire file from one branch; preserve the current requirement, TEST environment routing/configuration, and all existing target-branch key values.

`glb_site` does not use that reconciliation model. Treat one continuous wave of related requests as one branch lifecycle: create exactly one pure Zack requirement branch from the latest `origin/glb_v3`, validate locally on that source baseline, keep updating it for TEST and all follow-up fixes, use it for production handoff, and close it when production delivery is complete. The next unrelated request starts a new lifecycle and gets a new branch. The branch name is requirement-scoped, must accurately describe the current wave, must not be copied from an unrelated historical checkout, and must not include `_test`, `_newtest`, `_prod`, or another environment suffix; do not rename or re-date it during promotion. A request to update the existing/original branch always means the branch assigned to the current requirement wave. If that branch has not been established, propose its requirement-specific name before the first remote push rather than reusing whichever branch is currently checked out. Its ancestry, commits, and diff must contain only the current requirement. Do not merge or rebase `newtest` into it, do not copy unrelated test work into it, and do not create side branches or separate TEST and production branches unless the user explicitly requests that split. Test-environment integration is a deployment concern outside the requirement branch.

For `glb_site`, `test` and `newtest` are two different TEST lanes, not alternate names for one branch. The `test` lane is `.env.test` → `https://test2026.glbgpt.com` with `api2-test.glbgpt.com`/`api3-test.glbgpt.com`; the `newtest` lane is `.env.newtest` → `https://tw.broly.ai` with `https://tw.broly.ai` for public/API requests, `https://toms.broly.ai/oms-api/` for OMS, and `https://tw.broly.ai/features-api` for Features API. `testtapi2.broly.ai` is retired for newtest. Resolve and verify each service origin independently before release; merging one branch cannot satisfy the other lane. Keep the pure Zack branch as the code handoff and require an explicit target before any direct environment-branch integration.

After a requirement branch is first pushed, treat its published commit IDs as immutable. Keep it current by merging the latest production baseline into the same branch and pushing the resulting fast-forward update; do not rebase, reset, or force-push an equivalent rewrite. Git uses ancestry rather than author or matching content to decide divergence, so rewriting published SHAs creates fake conflicts for every consumer holding the old history. If published history is already structurally wrong, stop and coordinate an explicit repair after comparing all unique commits; never hide that repair inside routine TEST or production delivery.

Branch switches must also clear generated artifacts that can outlive source files. Use a clean Maven reactor build before running a backend jar from a different baseline, and clear/rebuild stale frontend output when necessary. Do not accept a successful incremental package as proof that the artifact matches the current branch if old `target`, `dist`, or framework cache content can still be included.

## Data First

For feature work, define the data shape before implementing business logic. This includes database tables, JSON payloads, public responses, AI operation plans, and frontend state.

If the data structure is unclear, write the uncertainty into the requirement spec and ask before coding.

Start with the smallest data model that completely supports the behavior confirmed for the current delivery. Every new table, persisted field, history record, snapshot, revision chain, and rollback mechanism must map to a named product behavior, operational requirement, integrity constraint, or proven query need. Do not add persistence merely because it may be useful later.

Before creating a parallel entity or history table, check whether an existing business table can represent the same object with a small number of explicit fields. Prefer current-state storage plus the workspace's existing audit facilities when the requirement does not ask users to inspect history or roll back. Keep a separate table only when lifecycle, ownership, cardinality, security, or query boundaries genuinely differ. Record the reason for each retained table in the requirement architecture so unnecessary structures can be challenged before SQL is written.

## Contract Evolution

When a JSON shape, database representation, or API contract evolves, separate four decisions instead of collapsing them into one prohibition:

1. The canonical format accepted for new writes.
2. The historical formats still accepted or normalized on reads and edits.
3. The migration and rollout order across producers, consumers, and stored data.
4. The evidence required before compatibility code or legacy fields can be removed.

A single canonical write shape does not by itself prove that legacy reads can be rejected immediately. Prefer tolerant reads plus canonical writes during a staged migration when that preserves availability without weakening validation. Remove compatibility only after target data and all active consumers are verified, or when the user explicitly accepts the incompatibility.

Apply strict validation at the narrowest layer that owns the invariant. Do not forbid a field across editors, APIs, tests, historical rows, and runtime readers merely because one persisted write path should stop emitting it. Tests may retain legacy fixtures when they are specifically proving migration or backward compatibility.

## Third-Party Provider Contracts

Model third-party integrations at the provider endpoint or adapter boundary first. When one provider documents a unified request contract for multiple models, use that contract consistently across the adapter. Do not infer a model-specific request shape merely because one model was the first successful probe.

- Treat provider documentation and confirmed endpoint-level examples as the default contract. Add a model-specific exception only when model-specific documentation or a controlled direct probe proves it is required.
- Keep request fields semantic and contract-based, such as aspect ratio, resolution tier, duration, and reference-media list. Observed output dimensions, file sizes, or fallback results are verification evidence, not request parameters.
- Resolve product-only values such as `auto` before submission when the provider requires a fixed enum or ignores the virtual value. Keep that resolution deterministic and test it separately from provider behavior.
- Verify at least one ordinary model through the shared contract and every claimed exception. Record the sanitized submitted field names, terminal provider status, and result metadata needed to prove the contract, without logging keys or large responses.
- Keep credential routing separate from payload routing. Different keys for different models do not by themselves justify different request-body formats.

## Public-Site Model Input Validation

When a `glb_site` model or tool adds image, video, audio, or document/file input, treat its frontend limits as model configuration rather than component-local behavior.

- Register the accepted formats, size, dimensions, duration, count, or ratio constraints in `glb_site/lib/image-model-config.ts` before wiring the input UI. Existing specialized configuration may be reused or migrated deliberately, but new limits must not be introduced only as constants inside a page or picker.
- Every input path for that model must consume the registered rule: direct upload, paste/drop, shared Media Library upload, selection of an existing/generated asset, and the final pre-submit guard where applicable. Merely declaring the configuration without calling it is incomplete.
- Frontend validation provides immediate feedback and reduces paid provider failures; it does not replace backend ownership, authorization, billing, format, size, metadata, or provider-contract validation.
- Record confirmed provider limits in the requirement spec and tests. Do not promote one failing sample, observed output property, or temporary provider incident into a permanent rule without documented confirmation.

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

### Provider Parity Is A Production Gate

TEST acceptance proves production readiness only when the promoted feature keeps the same functional provider path. For each provider-backed feature, compare the effective TEST and production configuration for provider/adapter, API version, model identifier, request and response contract, retry/fallback policy, feature switch, and billing path. Hosts, credentials, database endpoints, and cache endpoints remain environment-specific; the selected provider behavior does not.

- A production profile that selects a provider or fallback path different from the one accepted in TEST blocks delivery by default. A comment such as “production temporarily stays on the old provider” is not approval.
- An exception requires the user's explicit approval in the same production-delivery instruction, plus a recorded owner, reason, rollback condition, and real acceptance evidence for both paths.
- Validate both effective artifacts, not only YAML source. Run a non-mutating availability check against each environment's provider endpoint and confirm the intended model is published without printing credentials.
- Add a small profile-parity or packaged-config test when the repository can enforce the contract automatically. The test should fail when only one environment changes provider, model, or feature switch, and should verify credential presence without exposing its value.
- Release notes must state whether TEST and production provider behavior is identical. If it is not identical and no approved exception is recorded, do not push or hand off the release.

## Environment Switching And Temporary Verification

Before testing or debugging across local, test, and production, write down the active route in the requirement notes or final handoff:

- Frontend URL and deployed/static bundle version when relevant.
- API base URL actually used by the browser or client.
- Backend repository, branch/commit, service/container, and Spring/profile/runtime mode.
- Database environment and whether the operation is read-only or mutating.
- Runtime variables, provider keys, feature flags, and public origins that affect the flow.

Do not infer the active environment from a page URL alone. A local frontend can call a test API, a test API can point at a different database, and a deployed service can run a profile different from the YAML file being inspected. When behavior is surprising, prove the live request path with browser network details, service logs, or a read-only runtime check before changing code or data.

For frontend-to-backend flows, record the full request route, not only the page URL. A `glb_site` page can be served from localhost, test, or production while its `NEXT_PUBLIC_FEATURES_API_URL` points somewhere else. A `features-api` container can also read `newtest` or `newprod` profile values differently from a Kubernetes or Docker YAML template. Treat these as separate facts and verify both.

### Local Acceptance Runbook

Use this runbook for ordinary local OMS acceptance so port, authentication, Cloudflare, and stale-bundle work do not become user setup tasks.

1. **Lock repository and artifact identity first.** For an isolated requirement, record the absolute frontend/backend repository paths, branch, `HEAD`, and intended artifact paths. For every task-owned process, inspect its command line and working directory and prove that it came from those repositories. If a process or artifact came from the primary checkout, stop using it and rebuild from the isolated workspace; a correct port or successful health response cannot waive this gate.
2. **Inventory processes before starting anything.** Use `lsof -nP -iTCP:<port> -sTCP:LISTEN` (and a non-secret process inspection when needed) to identify the owner, checkout, and start time of every intended port. Never assume a listener belongs to the current requirement. Do not terminate or reuse a pre-existing service merely because its conventional port is convenient.
3. **Allocate task-local ports without committing them.** If the normal frontend or backend port is occupied, select an unused task-specific port through the startup command or process environment. Record the mapping in `test-notes.md`. Do not edit committed `.env`, YAML, API constants, or deployment templates solely to make local ports work.
4. **Start from the inside out.** Start required database/cache tunnels or local instances, then the backend from the current requirement's clean artifact, then the frontend from the current requirement's latest bundle. After a branch change, clear stale framework/build output before rebuilding. Never hand off a frontend whose required local backend has been stopped. If the backend uses a shared TEST database or cache, disable unrelated schedulers, queue consumers, recovery workers, and batch processors with their supported runtime switches; isolate any required consumer onto a task-local empty queue key. Confirm from startup logs that only the explicitly approved acceptance action can write shared data.
5. **Prove the complete route before UI acceptance.** Record the frontend URL, every effective browser/server API base, backend PID or container and profile, database/cache environment, and whether the flow can mutate TEST data. Verify health, CORS or the same-origin gateway, one public endpoint when applicable, and one representative protected endpoint. During a business action, prove the target backend received the request through bounded logs or an equivalent trace.
6. **Establish authentication in a controlled order.**
   - First, ask the application to validate the session already available in the chosen browser; do not inspect or extract browser cookies, local storage, passwords, or profiles.
   - If the session is absent or stale, inject only a TEST `newToken` that the user explicitly supplied or that is stored in an approved local workspace credential source. Validate it against the TEST user-information endpoint before writing it through the application's standard token path. Never print, commit, log, or copy it into requirement documents.
   - If no approved token is available, start the complete transparent local gateway/authentication path and use the approved TEST development Turnstile verification mechanism to perform the application's normal email login. Gateway and verification overrides must remain local, named, and removable; they may not synthesize user or business responses.
   - Use interactive Google/Apple login or a Cloudflare-protected production redirect only as the final supported option. A Cloudflare challenge on that path does not make the local build acceptance-ready; restore one of the controlled TEST paths before asking the user to continue.
7. **Verify authentication-dependent surfaces.** Before handoff, confirm the user-information request, entitlement/subscription request when relevant, Media Library or equivalent protected data, and the requirement's protected action no longer fail with an authentication error. Do not create permission, balance, price, or base-data changes merely to manufacture a passing account.
8. **Refresh the user's actual acceptance tab.** After the final build or restart, navigate or hard-refresh the exact tab the user will inspect, confirm its visible route, and prove it loads the newest executable bundle and intended API base. A successful check in a hidden or separate automation tab is insufficient when the user's open tab is stale.
9. **Keep the acceptance window stable.** Recheck listeners and health after long builds or authentication work. Keep task-started frontend, backend, gateway, tunnels, and isolated cache services running until the user finishes acceptance unless the user asks to stop them.
10. **Clean local verification state before release.** Remove local gateway routes, Turnstile development values, injected local tokens, localhost API overrides, task ports, and debug helpers from the release diff and build inputs. Scan the effective TEST/production artifacts for `localhost`, `127.0.0.1`, local-only route names, bypass values, and newly introduced credentials. Restore committed environment files to their target-environment values before any push or deployment handoff.

Before TEST delivery, turn the recorded route into a resolved release matrix: frontend profile plus public/server API URLs; backend commit, artifact, active profile, database and cache; peer-service/provider endpoints; feature switches; and each required credential's injection source without its value. Verify the effective bundle, jar/container config, and a bounded provider/auth check where available. Source configuration alone is not evidence of effective TEST routing. A current-requirement route that resolves to a local host, an unapproved production host, a missing credential source, or a wrong-checkout artifact is a release blocker. Report unrelated local literals inherited unchanged from the production baseline separately instead of either blocking blindly or using them to excuse a mixed route.

The acceptance handoff must say which steps above passed and identify any remaining unverified external dependency. Do not report “local verification complete” while authentication, the protected API, the required backend, or the user's actual browser tab is still blocked.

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
- A `glb_site` requirement branch must be audited against `origin/glb_v3` before every push. Before its first publication, rebuild a bad local candidate and replay only intended commits. After publication, preserve the remote ancestry and published SHAs, merge production updates normally, and stop for coordinated approval instead of force-pushing when an ancestry defect is discovered.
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
- Build a field-level migration contract for every updated business object: source field, target field, stable match key, expected matched/changed counts, and intentionally excluded fields. Include classification, lifecycle, route, permission, and display fields consumed by APIs or UI filters even when another field such as family or tag appears to describe the same concept. An excluded field marked “audit-only” still requires an explicit behavior-impact decision.
- Exclude runtime usage data: test users, balances, request records, logs, invite attempts, temporary predictions, debug rows, and one-off fixes.
- Query production before adding compatibility DDL such as optional `ALTER TABLE`. If production already has the target structure, move the DDL to an optional note instead of executing it as part of the main script.
- Include verification queries that prove the inserted or updated records are present and internally consistent.
- Include rollback SQL where practical, or explicitly explain why rollback must be manual.

Once a SQL artifact has executed in a shared environment, freeze that exact file content and SHA-256. Do not edit even comments or status text in the executed file; record execution status and evidence in `release.md`/`test-notes.md`, or create a new versioned SQL file for a correction. Keep the pre-change snapshot and execution log in local protected storage when the data is sensitive or rollback needs exact old values.

Database postchecks are necessary but not sufficient. After a production data change, verify the actual deployed consumer through the correct environment route: call the API or use the operator/user page and exercise every affected classification/filter path. Reconcile the visible/API cardinality with the SQL target counts before declaring the migration complete.

When IDs differ by environment, do not rely on a test ID as a universal constant. Resolve the target record by stable keys where possible, or document the exact production ID source and verification query.

For any feature that was validated in the test database and is moving to production, the default handoff must include:

- Schema DDL required by the production code path, or a verified statement that the production schema already matches.
- Durable data changes such as menu/action permissions, model registry rows, benchmark/config rows, system prompts, scheduled job definitions, or stable seed pages.
- Verification queries that operations can run after applying the script.
- Rollback SQL where practical.
- An explicit exclusion note for runtime/test data that must not be copied, such as upload history, generation records, user balances, request logs, temporary smoke pages, and one-off operator experiments.
