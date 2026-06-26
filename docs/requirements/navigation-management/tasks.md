# Navigation Management Tasks

## Status

Requirement revised. Previous first-pass implementation used `category + item + col-row position`; it must be refactored to the new `group + column + item` model. Sorting applies to columns and items only. Group ID must be visible in the OMS UI, while group code remains the stable key for frontend lookup.

## Tasks

### Task 1: Requirement Spec

Status: completed

- Create workspace documentation structure.
- Capture confirmed decisions.
- Replace old `1-1 position` model with the new three-level model:
  - Group
  - Column
  - Item
- Update API contracts, UI behavior, AI behavior, and acceptance criteria.

### Task 2: Database SQL Revision

Status: completed in DEV

- Replace old table plan with:
  - `nav_groups`
  - `nav_columns`
  - `nav_items`
- Use `sort_order` instead of `col` and `row`.
- Do not add `sort_order` to `nav_groups`.
- Keep group `id` as the database primary key and expose it in management responses.
- Add cascade behavior:
  - Delete group -> delete columns and items.
  - Delete column -> delete items.
- Keep SQL environment-neutral.
- Prepare rollback SQL.
- Confirm target environment before executing any SQL.
- DEV SQL executed on 2026-06-02 after user confirmation.

### Task 3: Backend Public Query API Revision

Status: completed locally

- Implement `GET /oms-api/navigation?type=top&groupCode=...`.
- Implement `GET /oms-api/navigation?type=bottom&groupCode=...`.
- Return exactly one selected group.
- Return columns and items ordered by `sort_order`.
- Keep public query unauthenticated.

### Task 4: Backend Management API Revision

Status: completed locally

- Implement group create, update, delete.
- Implement column create, update, delete.
- Implement item create, update, delete.
- Remove `position`, `col`, and `row` logic.
- Use `sortOrder` for column and item ordering only.
- Do not expose a group sort field in create/update APIs.
- Keep all write APIs authenticated.

### Task 5: AI Backend Revision

Status: completed locally

- Update AI snapshot to include groups, columns, and items.
- Update AI parse schema to use:
  - `groupId`
  - `columnId`
  - `itemId`
  - `sortOrder`
- Remove `position`, `col`, and `row` from AI operations.
- Keep parse retry behavior.
- Keep execute-all-or-rollback-all transaction behavior.
- Update model default to `deepseek-v4-flash` for v1 local/DEV verification.
- Return chat-style `reply` text in addition to executable operations.
- Make AI explain expected changes in plain language before execution.
- Make AI proactively propose group names, group codes, column choices, item names, URLs, and sort orders when safe.
- Change timeout retry behavior so network timeout does not wait for three full timeout windows.
- Add timing diagnostics for snapshot build, model call, response parsing, and total parse request.
- Keep API key backend-only and injected by configuration/environment.

### Task 6: glb_admin UI Revision

Status: completed locally

- Update `顶导/底导管理` page to show three levels:
  - Group list
  - Column list under selected group
  - Item list under selected column
- Display group ID in the group list/detail area.
- Add top/bottom tab or filter.
- Add group create/edit/delete.
- Do not provide group sorting controls.
- Add column create/edit/delete.
- Add item create/edit/delete.
- Replace item `位置` input with `排序`.
- Keep AI Edit panel, updated for the new operation model.
- Change AI panel to a chat-style message flow.
- Show user messages and AI replies in sequence.
- Show confirm-execute button inside AI replies that contain executable operations.
- Show AI's expected change summary before execution.
- Keep conversation history in the current frontend session.
- Show clear loading and timeout/failure states.

### Task 7: Menu SQL

Status: completed

- Add SQL script for the new menu.
- Put menu under `SEO信息配置`.
- Only create menu records and button permission records.
- Operator manually configures role permissions unless explicitly confirmed otherwise.

### Task 8: Local Integration Setup

Status: completed

- Run `glb_admin` on `http://localhost:8000`.
- Run local OMS backend on `http://localhost:8085/oms-api`.
- Keep backend database pointed at DEV MySQL.
- Use local Redis only as a temporary local runtime dependency when remote Redis is unavailable.
- Do not change shared database without confirmation.

### Task 9: Verification

Status: completed locally; visual browser verification still pending

- Verify public query without login.
- Verify management APIs with login.
- Verify group deletion cascades to columns and items.
- Verify column deletion cascades to items.
- Verify group ID is visible in the OMS UI.
- Verify group create/update has no sort field.
- Verify column ordering by `sort_order`.
- Verify item ordering by `sort_order`.
- Verify AI parse clarification and preview.
- Verify AI execute transaction rollback.
- Verify AI execute returns the latest navigation snapshot after success.
- Backend compile passed after the three-level refactor.
- Frontend type check found no navigation-related errors, but still has pre-existing non-navigation errors.
- Local frontend is running on `http://localhost:8000`.
- Local backend is running on `http://localhost:8085/oms-api`.
- Admin login verified with DEV credentials.
- `getRouters` verified `SEO信息配置 > 顶导/底导管理`.
- Public query verified without login for `type=top&groupCode=feature`.
- Write verification created and cleaned temporary `codex_verify_*` records.
- Verified item order by `sort_order`.
- Verified item update.
- Verified column deletion cascades to items.
- Verified group deletion removes the group.
- Verified AI execute transaction rollback by forcing one operation to fail.
- Verified AI execute success response includes `snapshot`; temporary `codex_snapshot_*` group was created and deleted during verification.
- Verified AI parse returns chat-style `reply` plus executable operations.
- Verified AI can proactively propose a group name and group code for a simple create-group request.
- Verified backend AI timing logs include snapshot, model, response parsing, and total request time.

### Task 10: AI Conversation And Performance Fix

Status: completed locally; pending final operator acceptance in DEV UI

- Reproduce simple AI parse timeout from the OMS UI.
- Measure request payload size and timing:
  - database snapshot build time
  - DeepSeek request duration
  - response parsing duration
  - total backend request time
- Compare direct DeepSeek call timing with backend AI parse timing.
- Review whether `deepseek-v4-pro` has higher latency than expected for this use case.
- Compare `deepseek-v4-flash` against `deepseek-v4-pro`.
- Reduce prompt complexity where possible.
- Avoid unnecessary retries on network timeout.
- Add `max_tokens` or equivalent response limit.
- Ensure simple tasks can return a preview reliably.
- Verify chat-style UX:
  - user sends message
  - AI replies naturally
  - AI suggests missing fields when safe
  - confirm button appears when operations are present
  - execute still requires operator confirmation

Current result:

- Backend AI retry behavior changed so network timeout does not wait through three full timeout windows.
- `max_tokens` was added.
- Prompt was shortened and changed to an operation-assistant style.
- Prompt was strengthened so safe create requests should return a preview with executable operations instead of only asking a clarification question.
- Direct DeepSeek test previously returned in about 2.4 seconds.
- Latest backend AI parse test returned in about 22.2 seconds:
  - snapshotMs: 1121
  - modelMs: 21068
  - responseParseMs: 26
  - totalMs: 22215
- `deepseek-v4-flash` first backend test returned in about 7.0 seconds:
  - snapshotMs: 1889
  - modelMs: 5105
  - responseParseMs: 6
- After prompt strengthening, `deepseek-v4-flash` returned a correct preview for "我想新建一个 Feature 页面用的顶导组" in about 11.7 seconds:
  - snapshotMs: 1914
  - modelMs: 9660
  - responseParseMs: 8
  - totalMs: 11700
  - status: `preview`
  - operations: `add_group` and `add_column`
- The remaining latency is mainly DeepSeek model response time, not database snapshot size or backend parsing.
- Latest verification did not execute the returned AI operations, so it did not create or delete DEV navigation data.

### Task 11: AI Multi-Turn Material Context Fix

Status: completed locally; pending operator acceptance before pushing remote

- Reproduce the case where the operator pastes `featuresCategories`, `featuresTopLinks`, and `featuresSecondaryLinks` in one turn.
- Treat data block names such as `featuresCategories`, `featuresTopLinks`, and `featuresSecondaryLinks` as examples only, not hard-coded business rules.
- Prefer a detected multi-column material block when the operator asks to create a group from pasted links and that complete column-item block is present.
- Keep clarification behavior only when the selected data block is still unclear after reading the message and material summary.
- Add backend material summarization before model calls:
  - detected data block name
  - column count
  - link count
  - column names and per-column link counts
- When the next user message selects a data block, pass that selected block name explicitly in the AI context.
- Require AI preview replies to state the selected block, expected column count, and expected link count.
- Verified through local AI parse, without execute:
  - Pasting `featuresCategories`, `featuresTopLinks`, and `featuresSecondaryLinks` together now returns a 5-column, 25-item `featuresCategories` preview instead of silently using the 5-item top-link block.
  - Selecting `featuresCategories` creates a 5-column, 25-item preview.
  - Selecting `featuresTopLinks` creates a 1-column, 5-item preview.

### Task 12: AI Response Format And Multi-Array Column Fix

Status: in progress locally

- Fix parse failure when the model returns natural-language text before strict JSON.
- Extract the first complete JSON object from an AI response when possible.
- Fail safely with no execution if no JSON object exists.
- When multiple single-column materials are selected together, create one column per material by default.
- Only merge multiple materials into one column when the operator explicitly asks for a merge.

### Task 13: AI Material Plan Expansion

Status: implemented locally; pending UI verification

- Add a lightweight `materialPlan` response path for large pasted materials.
- Keep compatibility with existing `operations` responses for small edits.
- Store detected material item details in backend parse context, not only counts:
  - material name
  - shape: single-column or multi-column
  - column names
  - item `name` and `url`
- Update the AI prompt:
  - for large batches, return `materialPlan` instead of all `add_item` operations
  - when multiple selected arrays are used together, return one planned column per array unless the operator explicitly asks to merge
- Expand `materialPlan` into concrete operations in backend code:
  - `create_group_from_materials` creates one `add_group`
  - `add_columns_to_existing_group_from_materials` does not create a group and uses the resolved existing `groupId`
  - one `add_column` per planned column
  - one `add_item` per detected link
  - continuous `sortOrder` generated by backend
- Validate expanded operations with the existing backend validation and transaction execution flow.
- Verify with the 3-material, 91-link case:
  - no JSON truncation
  - 3 columns generated
  - 91 items generated
  - no database change during parse
  - execute still requires operator confirmation

Current local implementation:

- Added `materialPlan` response support.
- Kept existing `operations` response compatibility.
- Backend now stores detected material item `name` and `url`, not only counts.
- Backend expands `materialPlan` into concrete operations before validation.
- Backend compile passed after the change.

### Task 14: AI Existing-Group Fill Guardrail

Status: implemented locally; pending UI verification

- Fix large-batch deterministic parsing so "填充/放入/放到/现有/不要新建" no longer becomes "新建组".
- Add `add_columns_to_existing_group_from_materials` for adding columns/items to an existing group.
- Pass the OMS page's selected group ID as `currentGroupId` in AI parse requests, so "current/existing group" can resolve to the group the operator is looking at.
- When the existing group can be uniquely resolved by group ID, code, name, or being the only group of that type, generate a preview with `add_column` and `add_item` only.
- When the operator asks to fill an existing group but the target group is ambiguous, return `clarification` listing candidate group IDs/codes instead of guessing or creating a new group.
- Keep `create_group_from_materials` only for explicit new-group intent.
- Review related hard-coded AI logic:
  - large material count is now an expansion strategy, not a new-group rule
  - examples and pasted dataset names remain context, not permanent business rules
  - prompt now separates new group plans from existing-group fill plans

## Current Notes

- Backend compile passed with JDK 8: `JAVA_HOME=$(/usr/libexec/java_home -v 1.8) mvn -pl ruoyi-admin -am -DskipTests compile`.
- Default JDK 21 can fail in existing Lombok/S3 code; use JDK 8 for this project.
- Frontend dependencies were installed with `npm install`.
- Frontend `npm run tsc` currently has pre-existing errors in `src/pages/system/menu/components/MenuFormFields.tsx` and old `API.RuleListItem` references in `src/services/api.ts`; no navigation-related TypeScript errors were reported in the previous first-pass UI.
- DEV schema now has `nav_groups`, `nav_columns`, and `nav_items`; old `nav_categories` was removed after confirmation. There is no production navigation data yet.
- 2026-06-02 three-level refactor is implemented locally and DEV schema has been updated after confirmation.
- DEV duplicate empty `SEO信息配置` parent menu `menu_id=2107` was deleted after confirmation. The remaining parent is `menu_id=2040`, and `顶导/底导管理` is under it as `menu_id=2112`.
- Temporary DEV verification records with prefix `codex_verify_*` were cleaned. Follow-up DB check returned zero matching groups, columns, and items.
- Temporary DEV AI snapshot verification records with prefix `codex_snapshot_*` were cleaned. Follow-up DB check returned zero matching groups.
- AI key/provider has been configured locally through environment variables.
- A direct DeepSeek call with `deepseek-v4-pro` returned successfully in about 2.4 seconds.
- Backend AI parse timeout/performance handling is tracked in Task 10 and remains in-scope for this version.
- DEV test group `new-group` / `新建组` was created by the operator's UI test and should be kept unless the operator explicitly asks to delete it.
