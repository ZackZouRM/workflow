# OMS Engineering Rules

This file collects durable engineering rules for OMS-related work. Requirement-specific choices still belong in that requirement's folder.

## Repository Use

Use the main repositories by default:

- `glb_admin`
- `yanfa-oms`
- `yanfa-feature-api`
- `yanfa-ai-api`

Do not duplicate these repositories for a new requirement unless the user explicitly asks for an isolated parallel workspace.

## Data First

For feature work, define the data shape before implementing business logic. This includes database tables, JSON payloads, public responses, AI operation plans, and frontend state.

If the data structure is unclear, write the uncertainty into the requirement spec and ask before coding.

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

## Logging

For RuoYi/Spring Boot services, keep logging compatible with Spring Boot's bootstrap path.

- Prefer `logback-spring.xml` under module resources.
- Avoid duplicate Logback config files.
- Avoid direct `JoranConfigurator` or `LoggerContext` initialization unless the existing project already uses it.
- After logging changes, verify packaged startup logs and confirm useful application logs are visible.

## Runtime Configuration

Environment-specific values belong in profiles, environment variables, deployment templates, or secret injection, not hard-coded code.

Before release, check:

- Code reads the variable.
- Deployment exposes the variable.
- Runtime is using the intended profile, endpoint, and database.

Test and production values must be reviewed separately.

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

## Release Hygiene

Before pushing or handing off:

- Fetch and incorporate the target remote branch when pushing shared branches.
- Check each affected repository's status.
- Review the actual diff for secrets, local URLs, test data, debug code, and environment switches.
- Confirm static frontend bundles deployed to the target environment include the new route/page.
- Include SQL, permission matrix, runtime variables, rollback notes, and manual steps in `release.md`.

