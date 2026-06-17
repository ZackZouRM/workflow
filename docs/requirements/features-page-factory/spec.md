# Requirement Spec: Features 页面工厂系统

## 1. Background

`/features/` 路由承载大量 AI 工具落地页，是 GlobalGPT 获客、转化、SEO/GEO 流量的重要入口。当前每个新页面从文案、SEO 配置到页面上线都依赖研发介入，通常需要 2-5 个研发日，且结构化数据、hreflang、canonical、免费试用模型等配置容易遗漏或无法灵活调整。

本需求要建设一套由 OMS 管理的 Features 页面工厂。运营通过 AI 会话生成页面配置，通过预览和 inline 编辑确认内容，再发布到线上。访客访问 features 页面时应看到服务端渲染出的完整 HTML、SEO 元数据和结构化数据，并能在未登录状态下体验有限次数的免费模型调用。

## 2. Goals

- 运营可以通过自然语言生成完整 features 页面配置，包括页面模块、SEO TDK、JSON-LD、9 种语言翻译、模型试用配置和导航引用。
- 运营可以在预览界面直接点击编辑文案和链接，保存为草稿后再发布。
- 未登录访客可以在 features 页面体验免费模型调用，额度耗尽后跳转主站订阅页。
- SEO Crawler 和 AI Crawler 可以抓取 SSR 输出的完整 HTML 和结构化数据。
- 新页面从需求输入到上线目标小于 2 小时，90% 以上新页面无需研发介入。
- Lighthouse SEO 评分目标不低于 95，结构化数据通过 Google Rich Results Test。
- 系统目标支持至少 5,000 个 features 页面同时在线。

## 3. Scope

### In Scope

- OMS 新增 `Features Page Management` 模块，作为独立 Tab 或独立页面入口。
- AI 会话流：左侧对话，右侧预览，支持一次生成多个页面并通过 Tab 切换预览。
- Inline 编辑：点击页面文案或链接后直接修改，英文修改后触发其他语言翻译。
- 页面配置模型和渲染逻辑，覆盖本期定义的 features 页面模块。
- 工具操作区模板：本期仅支持 `image-generator`。
- 模型试用配置：可用模型、默认模型、免费模型、免费次数、付费升级文案。
- SEO/GEO 自动化：TDK、JSON-LD、hreflang、canonical、sitemap、索引提交、og:image 合成。
- 9 种语言：`en`、`zh`、`ja`、`ko`、`es`、`fr`、`br`、`de`、`ru`，与 `GLB-site` 当前语言集保持一致。
- 独立免费调用服务：由 feature API 调第三方模型 API，不接入主站计费体系。
- IP + 设备号免费额度和基础防刷。
- 导航接入：页面只引用 `navTopGroupCode` 和 `navBottomGroupCode`，导航内容仍由已有导航模块维护。
- 发布前自动校验。
- 草稿/发布两态分离，发布时覆写生产配置。
- 编辑冲突检测，不做自动合并。
- OMS 新增 System Prompt 配置，让运营无需发版即可调整后续 AI 行为。System Prompt 入口放在系统管理下，不放在 SEO 信息配置下。

### Out Of Scope

- 不做平台结构内的已登录用户免费额度体系。
- 不做 `video-generator` 或 `tool-type` 模板。
- 不做 AI 会话历史持久化。
- 不做文档上传解析，AI 输入仅支持文本。
- 不做版本回滚、灰度发布、审核流、A/B 测试。
- 不做翻译人工逐语言审核流程。
- 不做细粒度权限，本期任何 OMS 后台登录用户都可使用。
- 不做批量导入或 CSV 批量生成。
- 不做生成内容水印。
- 不做拖拽排序。
- 不做 AI 接口签名机制，也不做 AI 接口按账号频次限制。
- 不维护导航数据。
- 不做 IP 共用场景的精细化风控，误伤可接受。

## 4. Users And Roles

- 普通未登录访客：访问 `/features/<path>`，使用免费体验额度，额度耗尽后跳转订阅页。
- 运营/管理员：在 OMS 创建、编辑、发布 features 页面，并维护 System Prompt。
- SEO Crawler / AI Crawler：抓取 SSR HTML、TDK、hreflang 和 JSON-LD。
- 系统/第三方服务：DeepSeek V4 Flash、第三方图片生成模型、Google Indexing API、Bing URL Submission API、导航独立 API。

## 5. User Flows

### New Page Via AI

1. 运营登录 OMS，进入 `Features Page Management`。
2. 点击 `New via AI`，进入左对话 + 右预览页面。
3. 选择工具操作区模板，本期只有 `image-generator`。
4. 输入自然语言需求，可一次描述多个页面。
5. AI 生成完整页面配置，包括模块、SEO、模型配置和多语言内容。
6. 右侧预览区渲染结果，多页面可通过 Tab 切换。
7. 运营追加修改意见或点击 `Confirm`，确认后写入草稿。
8. 运营点击 `Publish`，系统执行发布前校验，通过后覆写生产配置并立即生效。

### AI Edit Existing Page

1. 列表页点击 `AI Edit`，右侧加载当前线上配置预览。
2. 运营描述修改要求。
3. AI 只修改被提及的模块，未提及内容保持不变。
4. 如果运营要求修改导航内容，AI 应拒绝并引导去导航模块；如果只是修改 `navTopGroupCode` 或 `navBottomGroupCode`，可以生成修改计划。
5. 运营确认后写入草稿，再由运营手动发布。

### Inline Edit

1. 列表页点击 `Edit`，进入预览编辑页面。
2. 点击文案或链接进入 inline 编辑模式。
3. 修改英文内容后，其他 8 种语言自动重新翻译。
4. 保存为草稿，发布前仍需校验。

### Anonymous Free Trial

1. 未登录访客访问 `/features/<path>`。
2. 输入 prompt 并点击生成。
3. 前端请求 feature API，携带设备号；服务端从请求中识别 IP。
4. 服务端校验免费额度，额度足够则先扣减次数，再调用第三方模型并返回结果。
5. 额度耗尽或选择付费模型时，展示升级文案并跳转 `/subscribe?from=<path>`。

### System Prompt Management

1. 运营进入系统管理下的 `System Prompt` 配置页。
2. 编辑当前 features 页面工厂使用的 System Prompt。
3. 保存后立即对后续 AI 会话生效，不需要发版。

## 6. Repository Boundaries

- `glb_admin`：负责 OMS 操作界面，不保存 AI provider key，不直接调用 DeepSeek 或第三方模型。
- `yanfa-oms`：负责 features 页面配置存储、管理接口、发布校验、AI parse/execute、System Prompt 配置、公共页面配置读取接口，以及 AI 操作的后端校验与写入。
- `yanfa-feature-api`：负责匿名免费调用、IP + 设备指纹额度校验、第三方图片模型调用。
- `GLB-site`：负责 SSR features 页面渲染，按 path 拉取已发布配置、导航数据，并输出完整 HTML 和 JSON-LD。

Implementation note: `glb_admin` already has an older SEO Feature page under `seoManage/feature` using `/oms-api/seo/feature`. This requirement must use the new `/oms-api/features` module and should not silently reuse or change the old feature-management behavior unless a later decision explicitly merges them.

## 7. Page Config Schema

Draft schema:

```json
{
  "path": "ai-girl-generator",
  "status": "draft | published | unpublished",
  "version": 1,
  "lastEditor": "user_id_xxx",
  "lastEditAt": "2026-06-03T10:00:00Z",
  "publishedVersion": 0,
  "template": "image-generator",
  "primaryKeyword": "ai girl generator",
  "languages": ["en", "zh", "ja", "ko", "es", "fr", "br", "de", "ru"],
  "navTopGroupCode": "image-tools",
  "navBottomGroupCode": "features-bottom",
  "seo": {
    "title": { "en": "...", "zh": "..." },
    "description": { "en": "...", "zh": "..." },
    "keywords": ["ai girl generator", "ai girl image"],
    "canonical": "https://www.glbgpt.com/features/ai-girl-generator",
    "ogImage": "https://static.example.com/og/ai-girl-generator.png",
    "robots": "index, follow"
  },
  "modelConfig": {
    "availableModels": ["nano-banana-2", "gpt-image-2", "flux-2-pro"],
    "defaultModel": "nano-banana-2",
    "freeTrialModel": "nano-banana-2",
    "freeTrialCount": 3,
    "lockedModels": ["gpt-image-2", "flux-2-pro"],
    "upgradePrompt": { "en": "...", "zh": "..." }
  },
  "modules": [
    { "type": "promo-bar", "enabled": true, "order": 0, "config": {} },
    { "type": "tool-workspace", "enabled": true, "order": 1, "config": {} },
    { "type": "hero", "enabled": true, "order": 2, "config": {} },
    { "type": "how-to", "enabled": true, "order": 3, "config": {} },
    { "type": "examples", "enabled": true, "order": 4, "config": {} },
    { "type": "youtube", "enabled": true, "order": 5, "config": {} },
    { "type": "twitter", "enabled": true, "order": 6, "config": {} },
    { "type": "reddit", "enabled": true, "order": 7, "config": {} },
    { "type": "faq", "enabled": true, "order": 8, "config": {} },
    { "type": "related-links", "enabled": true, "order": 9, "config": {} }
  ],
  "translationStatus": {
    "en": "success",
    "zh": "success",
    "ko": "failed"
  }
}
```

All user-facing copy fields are i18n objects.

## 8. Module Config Summary

| Module | Key fields |
|---|---|
| promo-bar | text, ctaText, ctaUrl, dismissible, startAt, endAt |
| tool-workspace | template, inputMode, paramGroups, promptPresets, promptTemplate, generateButtonText |
| hero | h1, subtitle, heroImages |
| how-to | demoVideo, steps |
| examples | categories, items |
| youtube | title, subtitle, buttonText, buttonUrl, links |
| twitter | title, subtitle, buttonText, buttonUrl, links |
| reddit | title, subtitle, buttonText, buttonUrl, links |
| faq | items |
| related-links | mode, manualLinks |

Confirmed: The pasted requirement said "11 个模块", but the provided module list contained 9 modules at first. After the Social Proof split, the current page contract uses 10 module types: `promo-bar`, `tool-workspace`, `hero`, `how-to`, `examples`, `youtube`, `twitter`, `reddit`, `faq`, and `related-links`. The old `social-proof.platformGroups` contract is not accepted as a final page config anymore; editing or AI normalization must split it into the three platform modules before save or publish.

## 9. Model Registry And Execution Boundary

Code review notes:

- `yanfa-feature-api` currently has a direct image-generation service under `features-service`, but it is image-specific and has hard-coded defaults that must not become the new page-factory model registry.
- `yanfa-feature-api` also has a broader `platform-ai` task/queue system with model groups such as Flux, Runway, Luma, Vidu, Sora, Seedream, Kling, and others. That system includes billing/lifecycle concepts that this requirement explicitly does not want to reuse as the main site's paid quota system.
- `yanfa-oms` already has AI model and Robot management pages, but the page factory needs a smaller, safer registry of models that are allowed for anonymous free trial.

Implementation direction:

- Add a dedicated OMS model registry for features page factory, such as `features_model_registry`.
- Each model record declares `model_id`, display name, capability type (`llm`, `image`, `video`), execution adapter, provider model code, whether it is trial-eligible, and default UI/input schema.
- OMS AI generation and publish validation may only use model IDs from this registry.
- feature-api free execution must validate the requested model against the published page config and the registry before calling any provider or platform adapter.
- This avoids hard-coding a few model names inside AI prompts, frontend components, or feature-api controllers.

## 10. APIs And Services

### OMS APIs

Confirmed OMS API prefix: `/oms-api/features`.

Draft endpoint list:

```text
POST   /oms-api/features
PATCH  /oms-api/features/{path}
POST   /oms-api/features/{path}/publish
POST   /oms-api/features/{path}/unpublish
DELETE /oms-api/features/{path}
GET    /oms-api/features
GET    /oms-api/features/{path}
POST   /oms-api/features/ai/parse
POST   /oms-api/features/ai/execute
POST   /oms-api/features/translate
GET    /oms-api/features/system-prompt
PUT    /oms-api/features/system-prompt
```

All OMS management APIs require OMS login. AI parse can preview but must not write data. AI execute writes only after operator confirmation and backend validation.

### Feature API

```text
GET  /api/feature/page/{path}
POST /api/feature/generate
GET  /api/feature/trial-status
```

Feature API endpoints are unauthenticated for the visitor flow, but must apply IP + device number quota and rate limiting. The free execution API should be model-capability-aware instead of image-only, because future pages may call LLM, image, or video models.

### External Dependencies

- DeepSeek V4 Flash API for AI generation and translation.
- Third-party image model API for generated images.
- Navigation API: `GET https://tapi2.glbgpt.com/oms-api/navigation?type=top&groupCode=...`.
- Google Indexing API and Bing URL Submission API after publish.

Index submission and third-party model calls create real external effects. They require explicit confirmation before running against shared environments.

## 11. Database And Configuration

Draft tables from the pasted requirement. Confirmed: `standalone_free_trials` lives in the OMS database together with `features_pages` and `ai_system_prompts`.

```sql
CREATE TABLE features_pages (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  path VARCHAR(128) UNIQUE NOT NULL,
  status ENUM('draft', 'published', 'unpublished') NOT NULL DEFAULT 'draft',
  version INT NOT NULL DEFAULT 1,
  published_version INT NOT NULL DEFAULT 0,
  template VARCHAR(64) NOT NULL,
  primary_keyword VARCHAR(255),
  nav_top_group_code VARCHAR(64),
  nav_bottom_group_code VARCHAR(64),
  draft_config JSON,
  published_config JSON,
  translation_status JSON,
  last_editor VARCHAR(64),
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_status (status),
  INDEX idx_updated (updated_at)
);

CREATE TABLE standalone_free_trials (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  ip_address VARCHAR(64) NOT NULL,
  device_no VARCHAR(128) NOT NULL,
  feature_path VARCHAR(128) NOT NULL,
  model_id VARCHAR(64) NOT NULL,
  used_count INT NOT NULL DEFAULT 0,
  max_count INT NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uk_ip_device_feature (ip_address, device_no, feature_path),
  INDEX idx_feature (feature_path)
);

CREATE TABLE ai_system_prompts (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  scene VARCHAR(64) UNIQUE NOT NULL,
  content TEXT NOT NULL,
  last_editor VARCHAR(64),
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
```

Migration scripts must include UP and DOWN. Production SQL is executed by a designated person after DEV/test verification, not automatically by code.

Additional table required for model registry:

```sql
CREATE TABLE features_model_registry (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  model_id VARCHAR(64) UNIQUE NOT NULL,
  model_name VARCHAR(128) NOT NULL,
  capability VARCHAR(32) NOT NULL,          -- llm | image | video
  execution_adapter VARCHAR(64) NOT NULL,   -- feature_image_direct | platform_ai_task | llm_chat | reserved
  provider_model VARCHAR(128) NOT NULL,
  provider_config JSON,
  input_schema JSON,
  output_schema JSON,
  trial_eligible TINYINT NOT NULL DEFAULT 1,
  enabled TINYINT NOT NULL DEFAULT 1,
  cost_weight INT NOT NULL DEFAULT 1,
  sort_order INT NOT NULL DEFAULT 0,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_capability_enabled (capability, enabled),
  INDEX idx_sort (sort_order, id)
);
```

Configuration items:

- DeepSeek API key.
- Third-party model API key.
- Navigation API base URL.
- Navigation CDN/cache TTL.
- Translation retry count, default 3.
- AI retry count, default 3.

Initial data:

- Insert one default `ai_system_prompts.scene = 'features_page_factory'` record, only after target environment and exact SQL are confirmed.

## 12. AI Behavior

AI may:

- Generate full page configuration from natural language.
- Modify only requested page modules.
- Translate generated or edited English content into the other 8 languages.
- Ask clarification questions when intent is unclear.
- Reject requests that try to modify navigation content directly.
- Suggest page slugs, module copy, SEO metadata, model choices, and upgrade copy.

AI must not:

- Write the database directly.
- Publish pages directly.
- Modify navigation records.
- Use groupCode or modelId values that are absent from backend-provided context.
- Treat examples, pasted names, or temporary sample data as permanent business rules.

Backend application code must validate schemas, model IDs, nav group codes, required fields, permissions, and publish rules before any write. Batch writes must use transaction protection where applicable.

## 13. Validation And Edge Cases

Publish validation should include:

- title length no more than 60.
- description around 150-160.
- H1 non-empty and unique.
- image alt text non-empty.
- FAQ question/answer pairs complete.
- og:image is 1200x630.
- JSON-LD is valid.
- canonical is correct.
- at least one free model exists.
- free trial count is greater than 0.
- nav group codes exist.
- all configured model IDs exist in `features_model_registry`, are enabled, and match the page template capability.

Important edge cases:

- Edit conflict: version mismatch blocks save and asks the operator to refresh.
- Translation failure: failed languages keep English fallback and mark `translationStatus`, but do not block publish.
- Multi-page AI generation partial failure: successful pages can write draft, failed pages are listed in the AI message.
- Navigation API failure during SSR: render empty navigation and alert, do not block page render.
- Duplicate path: database uniqueness blocks write and asks the operator to change path.
- Deleted published page: remove from sitemap and return 404 on next crawler visit.
- System Prompt changes affect future requests, not already-sent requests.
- Published-page visibility may have a frontend/cache delay. Publish changes the stored published config immediately, but GLB-site/CDN cache may need a short time to refresh.

## 14. Acceptance Criteria

- AI can generate a complete page config from natural language, including modules, SEO, model config, navigation references, and all 9 languages.
- AI can generate multiple pages in one request and preview them in tabs.
- AI edit modifies only mentioned modules.
- AI rejects direct navigation-content edits and guides the operator to the navigation module.
- Confirm writes draft only; publish is a separate operator action.
- Inline editing supports text and links.
- Publishing validates all required rules and blocks invalid pages with clear messages.
- Published pages are served through SSR with full HTML, navigation, metadata, hreflang, canonical, and JSON-LD.
- Anonymous free trial is counted by IP + device number + feature path.
- Free trial count is deducted before calling the model provider.
- Free trial max count must come from the currently published page model configuration. If the operator increases or decreases a model's free count after a visitor already has a trial row, the next reservation must sync that row's `max_count` before checking quota.
- Social proof content is stored as three independent modules: `youtube`, `twitter`, and `reddit`. Each module has the common `title`, `subtitle`, `buttonText`, `buttonUrl` fields and a `links` array. Final draft/published JSON must not contain the old `social-proof` module.
- Free quota exhaustion or paid-model selection routes to `/subscribe?from=<path>`.
- Sitemap, index submission, og:image generation, and related-link updates run after publish without blocking the main publish request.
- System Prompt can be edited in OMS and affects subsequent AI requests.
- SQL migrations include UP and DOWN and are verified in DEV/test before production.

## 15. Risks And Production Notes

- This is a cross-system requirement, not a single OMS page. It touches OMS UI, OMS backend, feature API, SSR rendering, database tables, external AI, external model APIs, and search-engine submission APIs.
- Database schema/data changes, menu/config changes, API key configuration, deployments, service restarts, index submission, and third-party model calls are shared-environment changes and require explicit confirmation before execution.
- System Prompt has immediate effect and no rollback in v1; operators should manually keep a backup before saving major changes.
- Feature API is public and unauthenticated by design, so quota and rate-limit implementation must be verified carefully.
- The pasted requirement allows translation failure without blocking publish; this improves speed but may publish English fallback in some languages.
- `GLB-site` currently has language configuration for `en`, `zh`, `ja`, `ko`, `es`, `fr`, `br`, `de`, and `ru`. This requirement is confirmed to use that existing set.
- `yanfa-feature-api` currently has older browser-based one-time image-generation limiting. The new free-trial flow must use the confirmed OMS DB table and per-page quota rules instead of silently reusing that older one-time Redis-only limit.

## 16. Open Questions

- What initial model records should be inserted into `features_model_registry`?
- Which execution adapters should be implemented in v1: image direct only, platform AI task, LLM chat, or a subset?
- What rate-limit thresholds should feature API use for "same IP short-time high volume"?
- Confirmed URL pattern: English default `/features/<path>`; non-English `/<lang>/features/<path>`.
- Frontend-side planning will decide the concrete og:image generation/storage, sitemap update, index submission, and related-link matrix mechanisms.

## 17. Change Log

- 2026-06-03: Initial spec captured from pasted requirement and OMS workspace rules. Added implementation-boundary notes and open questions found during absorption.
- 2026-06-03: Confirmed OMS API prefix as `/oms-api/features`, module count as 9, SSR owner as `GLB-site`, and free-trial quota table location as OMS DB. og:image, sitemap, and index-submission implementation details are left for frontend-side planning.
- 2026-06-03: Confirmed languages as GLB-site's current 9-language set, URL pattern as `/features/<path>` and `/<lang>/features/<path>`, quota key as IP + device number, free count deduction before provider call, cache delay acceptable, OMS menu split between SEO and System Management, and Confirm/execute writes draft before Publish.
- 2026-06-10: Clarified that per-page model `freeTrialCount` is the source of truth for quota max count, and existing visitor trial rows must sync to the current published value on the next reservation instead of keeping the value from first insert.
- 2026-06-10: Changed Social Proof from one `social-proof.platformGroups` module into three independent modules: `youtube`, `twitter`, and `reddit`. The old module is not compatible as final JSON and must be split during edit/AI normalization.
