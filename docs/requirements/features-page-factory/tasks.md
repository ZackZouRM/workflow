# Features 页面工厂系统 Tasks

## Status

Requirement absorbed as a draft spec. No implementation has started. No code, database, menu, permission, deployment, remote branch, or third-party environment change has been made for this requirement.

## Execution Plan

### Phase 0: Contract Freeze Before Coding

Status: in progress

- Freeze database tables and rollback SQL.
- Freeze page config JSON schema and module config schemas.
- Freeze AI parse/execute request and response schemas.
- Freeze model registry fields and first supported execution adapters.
- Freeze feature-api free execution response shape for synchronous and asynchronous models.
- Freeze GLB-site URL and language behavior.

### Phase 1: OMS Backend Foundation

Status: pending

- Add SQL scripts only, without executing them until the user confirms the target DEV database.
- Add domain objects, Mapper XML, service interfaces, and service implementations in `yanfa-oms`, following the navigation module's RuoYi pattern.
- Implement `/oms-api/features` CRUD, draft update with optimistic lock, publish/unpublish, public published-config read, model registry read, and System Prompt APIs.
- Implement deterministic validation first: path, status, version, nav group codes, model IDs, languages, module schema, SEO fields.

### Phase 2: AI Service In OMS

Status: pending

- Build a dedicated features page factory AI service, based on the navigation AI service's safe shape:
  - `parse` only previews.
  - `execute` writes draft only after Confirm.
  - Publish remains a separate operator action.
  - backend extracts JSON safely from model output.
  - backend validates everything before writing.
- Do not hard-code one pasted page or one example module as a business rule.
- Keep module definitions in backend schema/config constants, not scattered inside prompts, React components, and feature-api.
- Pass model registry, nav group codes, page snapshot, template schema, and user message into AI context.
- Make AI reject direct navigation-content edits and only allow changing groupCode references.

### Phase 3: OMS UI

Status: pending

- Add `Features页面工厂` under `SEO信息配置`.
- Add `System Prompt` under System Management.
- Build list, AI creation/editing, draft detail, publish validation result, and inline editing UI.
- Keep inline editing schema-driven: editable fields come from module schema, not hard-coded DOM text selectors.
- Use explicit save/confirm/publish actions so operators can understand when draft changes and when online pages change.

### Phase 4: GLB-site SSR

Status: pending

- Add `/features/<path>` and `/<lang>/features/<path>` SSR routes.
- Fetch published config from `/oms-api/features/public/{path}` or the final public read endpoint.
- Fetch navigation by `navTopGroupCode` and `navBottomGroupCode`.
- Render 9 module types with full SSR HTML, metadata, canonical, hreflang, and JSON-LD.
- Hydrate only the tool workspace for visitor interaction.
- Accept cache delay after publish.

### Phase 5: Feature API Free Execution

Status: pending

- Add a public free execution endpoint that is capability-aware, not image-only.
- Validate path, device number, IP, published page config, free model, and model registry before provider call.
- Deduct quota before provider call with one atomic database update.
- Call the selected execution adapter.
- Return a common response shape for:
  - immediate result, such as LLM or quick image URL.
  - async task, such as video generation or platform queue tasks.
- Record every attempt in a log table for support and abuse review.

### Phase 6: Verification And Release Hygiene

Status: pending

- Verify SQL on DEV only after confirmation.
- Verify backend compile with JDK 8 where required.
- Verify OMS UI locally.
- Verify GLB-site SSR source output and browser behavior.
- Verify feature-api quota under concurrent attempts.
- Review diffs for secrets, hard-coded local URLs, temporary data, and environment switches before any remote branch action.

## Proposed Database Structure

This structure is a development draft. It should be confirmed before SQL is executed.

### `features_pages`

Stores draft and published page configs. One row is one feature page path.

```sql
CREATE TABLE features_pages (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  path VARCHAR(128) NOT NULL,
  status VARCHAR(32) NOT NULL DEFAULT 'draft',
  version INT NOT NULL DEFAULT 1,
  published_version INT NOT NULL DEFAULT 0,
  template VARCHAR(64) NOT NULL,
  primary_keyword VARCHAR(255),
  nav_top_group_code VARCHAR(128),
  nav_bottom_group_code VARCHAR(128),
  draft_config JSON,
  published_config JSON,
  translation_status JSON,
  last_editor VARCHAR(64),
  last_edit_at DATETIME,
  published_at DATETIME,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uk_features_pages_path (path),
  KEY idx_features_pages_status_updated (status, updated_at),
  KEY idx_features_pages_template (template)
);
```

Notes:

- `version` is the draft optimistic-lock version. Every draft save increments it.
- `published_version` records which draft version was published.
- `status` uses plain varchar for MySQL compatibility and safer future extension.
- `draft_config` and `published_config` are JSON so module schema can evolve without repeated table changes.

### `features_model_registry`

Stores the models that page factory is allowed to use. AI and feature-api must validate against this table.

```sql
CREATE TABLE features_model_registry (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  model_id VARCHAR(64) NOT NULL,
  model_name VARCHAR(128) NOT NULL,
  capability VARCHAR(32) NOT NULL,
  execution_adapter VARCHAR(64) NOT NULL,
  provider_model VARCHAR(128) NOT NULL,
  provider_config JSON,
  input_schema JSON,
  output_schema JSON,
  trial_eligible TINYINT NOT NULL DEFAULT 1,
  enabled TINYINT NOT NULL DEFAULT 1,
  cost_weight INT NOT NULL DEFAULT 1,
  sort_order INT NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uk_features_model_registry_model_id (model_id),
  KEY idx_features_model_registry_capability_enabled (capability, enabled),
  KEY idx_features_model_registry_sort (sort_order, id)
);
```

Suggested capability values:

- `llm`
- `image`
- `video`

Suggested v1 adapter values:

- `feature_image_direct`: calls the existing direct image API shape after removing hard-coded defaults.
- `platform_ai_task`: submits to platform AI task/queue adapters where we deliberately choose to support them.
- `llm_chat`: reserved for LLM text generation.

### `standalone_free_trials`

Stores the remaining free-trial state for an anonymous visitor on one page.

```sql
CREATE TABLE standalone_free_trials (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  ip_address VARCHAR(64) NOT NULL,
  device_no VARCHAR(128) NOT NULL,
  feature_path VARCHAR(128) NOT NULL,
  model_id VARCHAR(64) NOT NULL,
  used_count INT NOT NULL DEFAULT 0,
  max_count INT NOT NULL,
  first_used_at DATETIME,
  last_used_at DATETIME,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uk_standalone_free_trials_scope (ip_address, device_no, feature_path),
  KEY idx_standalone_free_trials_feature (feature_path),
  KEY idx_standalone_free_trials_device (device_no),
  KEY idx_standalone_free_trials_updated (updated_at)
);
```

Quota deduction rule:

- Before provider call, insert or update this row atomically.
- The update must only succeed when `used_count < max_count`.
- If quota is exhausted, do not call the provider.
- No automatic refund in v1 unless we explicitly add one later.

### `standalone_free_trial_records`

Stores every free execution attempt for debugging, abuse review, and support. This is necessary because the count is deducted before provider call.

```sql
CREATE TABLE standalone_free_trial_records (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  request_id VARCHAR(64) NOT NULL,
  trial_id BIGINT,
  ip_address VARCHAR(64) NOT NULL,
  device_no VARCHAR(128) NOT NULL,
  feature_path VARCHAR(128) NOT NULL,
  model_id VARCHAR(64) NOT NULL,
  capability VARCHAR(32) NOT NULL,
  status VARCHAR(32) NOT NULL,
  input_summary VARCHAR(1024),
  provider_task_id VARCHAR(128),
  result_url VARCHAR(1000),
  error_message VARCHAR(1000),
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uk_standalone_free_trial_records_request (request_id),
  KEY idx_standalone_free_trial_records_scope (feature_path, ip_address, device_no),
  KEY idx_standalone_free_trial_records_status (status, created_at),
  KEY idx_standalone_free_trial_records_provider_task (provider_task_id)
);
```

Suggested status values:

- `deducted`
- `provider_success`
- `provider_pending`
- `provider_failed`
- `blocked_no_quota`
- `blocked_invalid_model`

### `ai_system_prompts`

Stores the configurable prompt for the page factory. It remains shared with future AI scenes by `scene`.

```sql
CREATE TABLE ai_system_prompts (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  scene VARCHAR(64) NOT NULL,
  content MEDIUMTEXT NOT NULL,
  last_editor VARCHAR(64),
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uk_ai_system_prompts_scene (scene)
);
```

Initial row:

- `scene = 'features_page_factory'`

No row is inserted until the target environment and exact SQL are confirmed.

## Task 1: Requirement Alignment

Status: partially completed

- Capture pasted requirement into `docs/requirements/features-page-factory/spec.md`.
- Identify cross-repository ownership.
- Confirm API prefix for OMS endpoints: `/oms-api/features`.
- Confirm module count: use the 9 listed module types.
- Confirm SSR rendering project ownership: `GLB-site`.
- Confirm free-trial quota table ownership and database location: OMS DB.
- Confirm language set: use GLB-site current `en`, `zh`, `ja`, `ko`, `es`, `fr`, `br`, `de`, `ru`.
- Confirm URL pattern: English `/features/<path>`, non-English `/<lang>/features/<path>`.
- Confirm quota key: IP + device number, not device fingerprint.
- Confirm free-trial deduction timing: deduct before model provider call.
- Confirm cache behavior: publish may have frontend/cache delay.
- Confirm menu placement: `Features页面工厂` under `SEO信息配置`; `System Prompt` under System Management.
- Confirm model registry, execution adapters, third-party API details, and rate-limit thresholds.
- Keep the new module separate from the existing `seoManage/feature` and `/oms-api/seo/feature` unless explicitly merged later.
- Leave og:image storage, sitemap update, index submission, and related-link update mechanism to frontend-side planning.

## Task 2: Architecture And Data Contracts

Status: pending

- Define final page config schema.
- Define each module's full config schema.
- Update Social Proof schema to three final modules: `youtube`, `twitter`, and `reddit`; reject `social-proof` in final draft/published JSON.
- Define template contract for `image-generator`.
- Define model registry contract with capability and execution adapter fields.
- Define AI parse input and output contract.
- Define publish validation contract.
- Define draft/published state transition rules.
- Define SSR page read contract.
- Define feature API generate and trial-status contracts.
- Define navigation API integration and cache behavior.
- Define device number propagation and missing-device-number behavior.

## Task 3: Database Migration Plan

Status: pending

- Prepare UP and DOWN SQL for `features_pages`.
- Prepare UP and DOWN SQL for `standalone_free_trials` after database ownership is confirmed.
- Prepare UP and DOWN SQL for `features_model_registry`.
- Prepare UP and DOWN SQL for `ai_system_prompts`.
- Prepare default System Prompt insert SQL.
- Prepare rollback SQL where practical.
- Confirm target environment before any execution.
- Verify schema after execution in DEV/test only after user confirmation.

## Task 4: yanfa-oms Backend

Status: pending

- Implement features page create/update/delete/list/detail APIs.
- Implement draft and published config storage.
- Implement optimistic-lock conflict detection through `version`.
- Implement publish and unpublish APIs.
- Implement publish validation.
- Implement public published-config read API for SSR, if confirmed under `yanfa-oms`.
- Implement System Prompt read/update APIs.
- Implement AI parse API.
- Implement AI execute API that writes draft only after operator confirmation.
- Validate nav group codes against the navigation API or OMS navigation tables.
- Validate model IDs against `features_model_registry`.
- Keep AI provider key in backend configuration only.

## Task 5: AI Generation And Translation

Status: pending

- Draft default System Prompt for `features_page_factory`.
- Generate full page config for new page requests.
- Support multiple pages in one AI request.
- Support edit-page mode with current page snapshot.
- Modify only mentioned modules during AI edit.
- Reject direct navigation-content edits.
- Translate English content into the other 8 languages.
- Mark translation failures without blocking publish.
- Retry AI failure, invalid JSON, and schema failures according to final reliability rules.
- Return clear operator-facing error messages after retry exhaustion.

## Task 6: glb_admin UI

Status: pending

- Add `Features Page Management` entry or Tab.
- Build list page with path, status, last edit time, language count, filters, and actions.
- Build `New via AI` flow with left chat and right preview.
- Support multiple generated pages with preview tabs.
- Build AI edit flow for existing pages.
- Build inline preview editing for text and links.
- Render and edit `youtube`, `twitter`, and `reddit` as independent modules with common title/subtitle/button fields plus a links array.
- Trigger translation after English inline edits.
- Build publish validation error display with jump-to-field behavior.
- Build delete confirmation.
- Build conflict prompt for version mismatch.
- Build System Prompt editor.

## Task 7: SSR Features Rendering

Status: pending

- Implement in `GLB-site`; framework and local commands still need to be read from that project.
- Implement `/features/<path>` rendering from published config.
- Fetch top and bottom navigation by group code.
- Output full HTML for crawler visibility.
- Output TDK, canonical, hreflang, and JSON-LD.
- Hydrate only the interactive tool workspace on the client.
- Lazy-load images and avoid video preload.
- Handle navigation API failure with empty navigation plus alerting.
- Return 404 for missing or deleted pages.
- Render `youtube`, `twitter`, and `reddit` as separate page sections instead of splitting a legacy `social-proof` module at runtime.

## Task 8: yanfa-feature-api Free Trial Service

Status: pending

- Implement public generate API.
- Implement public trial-status API.
- Store and check free trial usage by IP + device number + feature path in OMS DB.
- Deduct free count before calling the model provider.
- Sync existing quota rows to the currently published page model `freeTrialCount` before checking quota, so backend page-config changes take effect for old devices.
- Enforce free model and locked model behavior.
- Add same-IP short-window rate limiting.
- Call the configured model execution adapter. Do not hard-code the service as image-only.
- Return upgrade prompt and subscribe URL when quota is exhausted.
- Avoid integrating this flow with the main site's paid quota system in v1.

## Task 9: SEO/GEO Post-Publish Jobs

Status: pending frontend-side planning

- Generate or update sitemap entries for all 9 language URLs.
- Generate og:image and store final URL.
- Submit URL to Google Indexing API after publish.
- Submit URL to Bing URL Submission API after publish.
- Update related-link matrix after publish.
- Keep these jobs asynchronous so publish is not blocked.
- Confirm before running any real indexing submission or third-party external-effect call.

## Task 10: Verification Plan

Status: pending

- Verify OMS APIs with authenticated login.
- Verify public SSR config read without login.
- Verify feature API generate and trial-status without login.
- Verify AI generation, AI edit, AI rejection, and partial multi-page failure.
- Verify inline editing and translation behavior.
- Verify publish validation blocks invalid pages.
- Verify draft publish does not affect production until Publish is clicked.
- Verify conflict detection with stale version.
- Verify SEO output through page source and structured-data tests.
- Verify anonymous free trial count and quota exhaustion.
- Verify navigation API failure fallback.
- Verify database rollback scripts in non-production where appropriate.
- Run backend build/tests for touched services.
- Run frontend type-check/build for touched UI.
- Run browser smoke tests for OMS and SSR pages.

## Current Notes

- This requirement is production-sensitive because it touches public pages, anonymous model calls, search-index submission, database schema, OMS configuration, and external APIs.
- No shared environment change may be executed without explicit confirmation.
- Existing navigation management remains a separate module; this requirement should reference navigation groups by `groupCode` only.
- AI must generate and preview structured operations/configuration, but backend code remains responsible for validation and writes.
- 2026-06-10 test finding: `al-six-pack-generator` jumped to `/home` because OMS `standalone_free_trials` kept an old `max_count=1` row after the page JSON was changed to 99. Fix requires runtime quota max sync plus a one-time test-data correction for existing rows.
- 2026-06-10 local change request: Social Proof must be split into `youtube`, `twitter`, and `reddit` modules. The old `social-proof` module is not compatible as final JSON; code should split it during normalization and then remove it.
