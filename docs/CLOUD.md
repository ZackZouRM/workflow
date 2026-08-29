# OMS Project Guide

## Background

The OMS workspace contains multiple repositories that together support GlobalGPT operational management, feature APIs, and management UI work.

Current child projects:

- `glb_admin`: OMS management frontend, built with Umi Max, React, Ant Design Pro.
- `glb_site`: GlobalGPT public site frontend, including public tools and feature pages.
- `yanfa-oms`: OMS backend service, based on RuoYi, exposing `/oms-api/...` APIs and managing OMS database data.
- `yanfa-feature-api`: Features API backend service for GlobalGPT feature tools.
- `yanfa-ai-api`: AI platform/service repository used when a requirement explicitly touches shared AI capability boundaries.

## Document Inheritance

This file is the long-lived project guide for the OMS workspace. Read it before starting a new requirement.

Use the documents in this order:

1. `AGENTS.md`: collaboration rules and boundaries that apply to all work in this workspace.
2. `docs/CLOUD.md`: project context, repository boundaries, environment policy, and durable engineering principles.
3. `docs/WORKFLOW.md`: how requirements move from discussion to design, tasks, implementation, verification, and release.
4. `docs/DESIGN.md`: durable design guidance and design proposal expectations.
5. `docs/ENGINEERING.md`: durable engineering, permission, logging, database, AI, and release rules.
6. `docs/ARCHITECTURE.md`: active repository and system boundary map.
7. `docs/ROADMAP.md`: durable roadmap and active requirement areas.
8. `docs/requirements/<requirement-slug>/`: one requirement's spec, design, HTML design preview when there is visible UI, tasks, changelog, test notes, release notes, and SQL.

Do not put one feature's temporary details into this project guide. Put those details into that feature's requirement spec or task file.

## Working Principle

This workspace uses a spec-driven development process. Requirements should be written down before implementation, with data structures defined before business logic and UI details.

For each meaningful feature:

1. Write or update the requirement spec.
2. Write a readable design proposal for M/L work, with a static HTML preview when there is visible UI.
3. Confirm data model and API contracts.
4. Split the work into tasks.
5. Implement in small, reviewable steps.
6. Verify against acceptance criteria.
7. Prepare release notes when shared environments, deployments, SQL, permissions, or runtime config are involved.
8. Record changes in the requirement changelog instead of rewriting history.

Because the primary user is a technical product owner, explain important decisions in plain business language first, then provide enough technical detail to support a real decision. Avoid basic tutorial explanations, but be concrete about APIs, branches, SQL, runtime variables, and deployment risk.

Examples, pasted field names, demo URLs, and temporary sample data are not permanent rules by default. Treat them as context or few-shot examples unless the requirement explicitly confirms them as business rules.

Do not let implementation shortcuts override business intent. A large payload, many links, a common variable name, or a convenient fallback path may change how the system processes data, but it must not decide whether the business action is "create new", "fill existing", "replace", "delete", or "merge". If the operator asks to work on an existing/current object, the system should resolve that object from explicit context; if it cannot, it should ask for clarification instead of guessing or creating a new object.

## Roadmap

Current roadmap lives in `docs/ROADMAP.md`. Requirement-specific version plans live inside each requirement folder.

## Repository Roles

`glb_admin` is responsible for operator-facing UI. It should call OMS backend APIs and should not hold secret keys or directly call AI provider APIs. UI work should favor clear operator workflows over decorative pages.

`glb_site` is responsible for GlobalGPT public pages and user-facing tools. Public route, authentication, browser cookie, SEO/SSR, static bundle, and deployed asset-hash checks belong to this repository when a requirement affects the live site.

In OMS release conversations, the shorthand "前端" refers only to `glb_site`. Do not apply "frontend branch" habits to `glb_admin`. Treat `glb_admin` as the OMS admin console and release it directly to the requested admin/backend target branch, normally `new_master` for production, unless the user explicitly asks for a separate admin branch.

`yanfa-oms` is responsible for OMS data storage, permissions, public read APIs, management APIs, AI parse APIs, and transactional execution of AI operation plans.

`yanfa-feature-api` remains responsible for feature tool APIs. It is not the primary home for OMS navigation configuration unless a later spec explicitly changes that boundary.

When a requirement spans repositories, the spec should state which repositories are affected and which are not. Avoid assuming a change belongs in only one repository when the business flow crosses frontend, OMS backend, feature APIs, and AI platform services.

Active requirements use the shared repository set by default. Do not create a copied repository per requirement. Parallel workspace copies are allowed only when the user explicitly asks for isolated parallel work, and they should live under `workspaces/<requirement-slug>/` or be archived under `archive/workspaces/`.

For cross-repository requirements, release ownership is per repository. A repository is not "done" merely because the working tree is clean or another repository was pushed. Before production handoff, compare each affected repository with its production target branch and record the exact commit that must be deployed.

## Backend Build And Runtime Notes

`yanfa-oms` is a multi-module Maven backend. Local compilation of one module is not always enough to prove that the launched service is using the newest code. When running `ruoyi-admin` directly, check whether it loads sibling module classes from the reactor build or an installed jar from the local Maven repository.

For backend changes in shared modules such as `ruoyi-system`, verification should match the intended runtime path. If the service is started from `ruoyi-admin` and depends on a jar, install or package the changed module before restarting the service. Otherwise local tests can accidentally exercise an older jar even though source code has been edited.

When reading deployment or test-server logs, first classify the result in plain terms:

- Did the service fail to start, restart repeatedly, or fail health checks?
- Did the service start successfully but an API later failed?
- Is the log showing framework startup noise or configuration warnings that predate the current change?

Do not treat every `ERROR` line as the root cause by itself. Look for the final startup state, the first real exception stack trace, and the user-facing symptom before deciding whether a code rollback or a targeted fix is needed.

For RuoYi/Spring Boot logging, keep logging configuration compatible with Spring Boot's startup path. Prefer `logback-spring.xml` in the module resources and avoid duplicate `logback.xml` files or direct Logback bootstrap code unless the project already uses that pattern. Keep runtime logs low-volume in hot paths, with detailed diagnostics gated behind `DEBUG`, and never dump large payloads or secrets. After changing logging, verify that the packaged service starts without Logback parser errors and that useful application logs are visible to operations.

## API Runtime And Docker Rules

API runtime configuration must stay simple, explicit, and tied to the service that actually consumes it. A release handoff should not ask operations to infer where a key belongs.

For every API, AI provider, storage, or cross-service integration that needs runtime variables, record all of the following before release:

1. The exact repository and service/container that consumes the variable.
2. The application configuration path that reads it, such as Spring `application.yml` placeholders.
3. The deployment template, Docker compose file, Kubernetes YAML, or Jenkins replacement point that must expose it.
4. Which values are secrets and must be injected by deployment tooling, not committed.
5. The default or non-secret values that can safely live in code.

Do not mix environment variables from older or neighboring requirements into a new release note. If a previous feature used a similarly named AI key or Docker injection step, treat it only as a mechanical reference for deployment style, not as a dependency.

Before saying a Docker or Jenkins deployment is ready, check both sides:

- Application side: the code reads the variable through configuration and has a safe default when appropriate.
- Deployment side: the runtime YAML or Docker command contains the exact env name or a placeholder that the pipeline can replace.

For any production release, environment variables are part of the requirement, not a late deployment detail. Before handoff, prepare a small environment matrix for every affected service:

- Test profile, service URL, database target, internal cross-service base URL, and third-party provider variables.
- Production profile, service URL, database target, internal cross-service base URL, and third-party provider variables.
- Which values are safe defaults, which values must be injected by secrets, and which values must never be copied from test to production.

Do not assume a deployment is correct because the code supports an environment variable. Verify all three layers:

1. Code layer: the application reads the variable through `application.yml`, Spring profile config, or equivalent runtime config.
2. Deployment layer: the Docker command, Kubernetes YAML, Jenkins replacement step, or server startup script actually exposes the variable for that environment.
3. Runtime layer: the running container/process is using the intended profile and endpoint. When behavior is wrong, check the live runtime value or logs before concluding that the business data is wrong.

Testing and production values must be reviewed separately. A test profile such as `newtest`, a test API domain, a test database, or a test OMS base URL is never acceptable evidence that production is configured. Likewise, a production profile or production base URL must not be used during local or shared test verification unless that is the explicit goal and risk is acknowledged.

The current `glb_site` `newtest` routing contract uses separate service origins: `https://tw.broly.ai` is the TEST public/API gateway, `https://toms.broly.ai/oms-api/` is the TEST OMS public base, and `https://tw.broly.ai/features-api` is the TEST Features API base. `testtapi2.broly.ai` is retired for current `newtest` builds and runtime configuration; older requirement records are historical evidence only. Release checks must verify every effective bundle variable and live route separately, not infer the OMS origin from the main-site API base.

If the code lives in one repository but the deployment YAML lives in another historical deployment repository, call that out plainly in the handoff. The handoff should say "put this key in this container" rather than only naming the code repository.

For Docker builds, verify the build context and packaged artifact path match the actual Dockerfile. If a Dockerfile copies `module/target/*.jar`, the release note must include the Maven package command and the repository root that should be used as Docker build context.

Pushing code is not deployment. When a user reports that a production or test page still shows old behavior, first verify:

- The frontend bundle or backend service is actually deployed from the expected commit.
- The running service uses the expected profile and API/database target.
- The durable data rows required by the feature exist in the target database.
- The browser or downstream service is reading the new public API response, not cached or stale data.

## Environment Policy

The system must support DEV, test, and production databases. Code should not hard-code database names, hosts, credentials, or provider secrets. Environment-specific values should be supplied through Spring profiles, configuration files, or environment variables.

Shared environment changes require explicit confirmation before execution. This includes DEV, test, and production database schema or data changes; menu and permission records; role assignments; system configuration; deployments; service restarts; scheduled jobs; and third-party API calls with real effects.

Local development and debugging should stay local until the user explicitly asks to push, merge, deploy, or update a shared branch/environment.

Local workspace-only connection details may be kept in `.local/ENVIRONMENT_ACCESS.md` for convenience. That file is not part of the project guide and must not be committed or shared. Stored credentials only remove repeated copy-paste; they do not remove the requirement to confirm shared environment mutations.

### Frontend API Routing Checks

Frontend URLs and backend targets are separate facts. `glb_admin` can serve the same local URL while calling different backend environments through `API_BASE_URL`; `glb_site` can serve a local or deployed page while calling a different `features-api` through `NEXT_PUBLIC_FEATURES_API_URL`. Therefore a browser URL such as `http://localhost:8000`, `http://localhost:3001`, `https://tw.broly.ai`, or `https://www.glbgpt.com` does not by itself prove which backend received the request.

Before any browser-based local verification:

1. Confirm the frontend startup command and effective API base variables, such as `API_BASE_URL`, `NEXT_PUBLIC_API_URL`, and `NEXT_PUBLIC_FEATURES_API_URL`.
2. For local backend verification, start `glb_admin` with `API_BASE_URL=http://localhost:8085`.
3. For local generated-page verification, start `glb_site` with the intended `NEXT_PUBLIC_FEATURES_API_URL`; use a local `features-api` only when the goal is local backend verification, and use the test `features-api` only when the goal is shared test verification.
4. Confirm the target backend process or deployment is running and that a simple protected or public endpoint responds from that backend.
5. During AI/API debugging, verify the request appears in the intended backend logs or produces a traceable database/API record before interpreting the browser response.
6. If testing the shared test environment, use the test frontend and test API endpoint intentionally. Do not mix local frontend, remote API, and local backend results in the same conclusion.

When reporting verification, state the frontend URL, API base URL, backend service or PID/deployment, and database environment. If any of these are unknown, do not claim local verification is complete.

For release handoff, test and production routes must be listed separately. Features Page Factory is the reference example:

- Test generated pages should call the test `features-api` base URL through `NEXT_PUBLIC_FEATURES_API_URL` (`https://tw.broly.ai/features-api` for `newtest`).
- Production generated pages should call the production `features-api` base URL through `NEXT_PUBLIC_FEATURES_API_URL`.
- Test `features-api` should run the test profile and point `OMS_FEATURES_BASE_URL` at the test OMS API (`https://toms.broly.ai/oms-api/` for `newtest`).
- Production `features-api` should run the production profile and point `OMS_FEATURES_BASE_URL` at the production OMS API.
- Provider secrets must be present in the running service environment, not only in source code or an unrelated YAML file.

### Browser Regression Checks

Local and test browser checks are not a formality. They catch the gaps that unit tests and direct API calls miss: wrong API base URLs, stale frontend bundles, bad redirects, hidden login state, missing menu permissions, wrong public JSON shape, and user-facing messages that do not match the backend error.

For UI or end-to-end workflow work:

1. Start the actual frontend that the operator or visitor will use.
2. Confirm which backend and database it is calling.
3. Open the route in the in-app browser.
4. Perform the main user flow yourself, including the final save, publish, upload, generate, or confirm action when the environment allows it.
5. If the browser result disagrees with an API test, inspect the browser request and the target backend logs before deciding which layer is wrong.
6. Record the tested URL, API base URL, backend target, database target, and outcome in the task note or final handoff.

Do not ask the user to repeatedly retry a workflow until the local or test routing is proven and the browser symptom has been inspected once by the agent.

## System Data Policy

Mature admin systems already have installed base data such as parent menus, permissions, roles, users, dictionaries, tenants, and configuration records. Feature SQL and code should not silently create or repair that base data.

When a feature needs to attach to existing system data, query and identify the exact existing record. If it is missing, duplicated, renamed, or structurally different from expected, report the finding and wait for confirmation instead of creating a fallback parent or duplicate record.

Admin permission delivery has three separate layers:

1. Page/menu registration: the page must exist in `sys_menu` and be attached to the confirmed parent menu.
2. Action permission registration: every protected backend action must have a matching assignable permission node, normally an `F` button/action under the page menu.
3. Role binding: assigning those permissions to a role is a shared environment data change and must be explicitly confirmed before automation changes `sys_role_menu`.

When a feature adds protected operations such as add, edit, delete, AI execution, export, approval, or grant, the release SQL must include the action permission nodes or explain why the page is read-only. Verification should query both the permission nodes and the intended role bindings, then test with a non-super-admin account when feasible.

For production SQL copied from test behavior, separate durable feature data from runtime usage data. Schema, menus, permissions, model registry rows, confirmed seed configuration, and system prompts may belong in release SQL. Test visitor quota rows, request records, debug rows, temporary examples, and one-off operator experiments usually must not be copied to production.

Durable model/config registry rows are release data, not runtime noise. If code validates against a registry table, a missing or disabled registry row can make a freshly deployed feature look broken. Production SQL handoff must either include those rows or explicitly state that the feature will remain unavailable until operations applies them.

## AI Feature Policy

AI-assisted features should separate AI judgment from application authority.

AI may:

- Understand operator intent.
- Suggest names, codes, grouping, and sorting.
- Explain the expected change in natural language.
- Draft a structured preview plan.

Application code must:

- Parse deterministic inputs when practical.
- Validate IDs, permissions, required fields, and operation references.
- Expand large deterministic operation details from structured plans instead of forcing AI to output every row.
- Execute changes only after operator confirmation.
- Use transactions for all-or-nothing execution when a batch operation changes shared data.
- Keep provider keys and secrets in backend configuration, not in frontend code.

Prompt rules should be kept as general principles. Avoid turning one pasted example, variable name, or frontend snippet into a hard-coded business rule.

For AI batch operations, deterministic backend shortcuts are allowed only after the business intent is known. Do not use item count, message length, or "large material" detection as a reason to choose a destructive or structural operation such as creating a new group, replacing existing data, or deleting records. Large-material logic should only help summarize, expand, validate, or split work safely.

## Delivery Hygiene

Before pushing or handing off, keep code clean:

- Remove local-only API endpoints, temporary test data, and one-off debugging changes.
- Do not commit plaintext secrets.
- Check the actual diff being committed for secrets and environment switches; broad repository scans can surface historical issues, but the current change set is the release gate.
- Run suitable build, type-check, or smoke tests for the touched repositories.
- Report what was verified and what still needs manual or environment-specific testing.
- For backend config changes, include a packaged-startup or deployment-log check when practical, especially for logging, profiles, datasource, Redis, and third-party provider settings.
- For admin features, include a permission matrix in the handoff: page permission, action permissions, whether role binding is included, and the exact manual steps remaining for operations.

For project closure, update the durable docs with lessons that will prevent repeat mistakes. Good closure notes are operational rules, not a diary: what to check next time, where to verify it, and which ambiguity caused risk.
