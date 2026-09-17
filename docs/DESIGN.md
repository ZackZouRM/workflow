# OMS Design Guide

This file defines durable design principles for OMS and GlobalGPT operational tools. Requirement-specific designs belong in `docs/requirements/<slug>/design.md` and, when there is visible UI, `docs/requirements/<slug>/design-preview.html`.

## Audience

The primary collaborator is not a developer, and many OMS users are operators. Design proposals should be readable in plain language before technical details.

OMS pages are work tools. They should be clear, dense, predictable, and easy to verify. Avoid marketing-style layouts for internal admin pages.

## Requirement Design Proposal

For M or L requirements, create `design.md` before coding. It should cover:

- User entry point and main workflow.
- Page layout and important controls.
- Empty, loading, error, success, and confirmation states.
- Data structures and API contracts.
- Permission behavior and role impact.
- AI preview/confirmation behavior when AI is involved.
- Known tradeoffs and deferred scope.

When the requirement has a clear primary visual page — a `glb_site` public page, a brand-new page, or a page with a new visual direction — also create `design-preview.html`. Requirements that only reuse existing `glb_admin` Antd patterns do not require it unless the user asks.

The HTML preview is for visual confirmation. It should:

- Be a standalone static HTML file that can be opened locally.
- **Be written in English — every string inside the mocked product surface.** Button labels, menu items, tab names, empty states, tooltips, badges, sample content: all English, because the product ships in English and the user judges the mock against the live UI. A Chinese label in the mock is a defect even when the conversation is in Chinese. Explanatory scaffolding *around* the mock — the intro note, decision lists, comparison tables, annotations — follows the conversation language.
- **Never invent data that implies a capability the product does not have.** A fabricated metric ("recognition confidence 96%"), status, count, or field reads as a committed feature and will be built. If the underlying field does not exist in the repository, or exists but is unpopulated, either leave it out or label it explicitly as a placeholder. Check the data model before putting a number on screen.
- Include basic colors, spacing, typography, and layout.
- **Preserve existing assets and content unless removal was explicitly requested.** When redesigning a surface that already ships — tutorial carousels, demo videos, illustrations, copy — carry the current items over by default and change only what the user named. Read the component's full data definition first: replacing rich existing content (e.g. three demo `.mp4` cases) with your own simplified version destroys work that was already validated with users.
- Show representative local UI pieces, such as filters, tabs, table rows, forms, drawers, cards, toolbars, preview panels, or empty/error/success states.
- Use realistic labels and sample content from the requirement, while keeping examples clearly non-binding unless confirmed.
- Be readable and scannable for a non-developer.
- Avoid hiding important behavior in prose only; the key workflow should be visible in the mock.

For a page that lives inside an existing product, the preview must be **repository-grounded**, not invented. Before drawing it, read the target repository's current route, app shell, shared header/sidebar, layout widths, typography, spacing, color tokens, breakpoints, component states, and reusable assets — then reuse those. Do not build a parallel design system or a generic marketing-page layout next to a product that already has one. Use real project assets and representative current data; label genuine placeholders as placeholders, and never let a placeholder quietly become a business rule. Record in `design.md` which existing pages/components/assets were used as reference, plus any deliberate visual deviation that needs sign-off. Render the preview in a browser at the representative desktop viewport (and any in-scope responsive viewport) and compare it against the real product before asking the user to review.

The bar: the user should be able to judge it as a credible extension of the current product — shell, density, hierarchy, card behavior, media treatment, and the important states all visibly representative. Data wiring and full business logic may stay mocked.

The HTML preview does not need:

- A real backend connection.
- Complete routing.
- Full production interaction.
- Production-level polish for states outside the proposal, as long as the in-scope page and its core states meet the repository-grounded fidelity bar above.

## OMS UI Principles

- Prefer tables, forms, filters, tabs, drawers, and modals that match existing `glb_admin` patterns.
- Use Chinese labels for OMS business pages unless the existing module already uses English.
- Use explicit save, confirm, publish, or execute actions when data changes shared or production behavior.
- Show destructive actions with confirmation.
- Keep operational feedback simple: success, failure reason, and next action.
- Keep page controls close to the data they affect.
- Do not hide production-impacting behavior behind decorative or ambiguous UI.

## Frontend/Product Pages

For public GlobalGPT pages, the requirement design should state whether the page is:

- A tool surface.
- A landing/SEO page.
- A hybrid feature page with SSR content and interactive tool workspace.

The design should define actual user actions, not only page sections. If SEO or crawler behavior matters, include metadata, structured data, canonical, hreflang, and rendered HTML expectations in the design proposal.

## AI Interaction Design

AI features should feel like operator assistance, not uncontrolled automation.

- AI may suggest and explain.
- The page should show a readable preview before shared data changes.
- Execution should require explicit user confirmation.
- The backend must validate the final operation plan.
- If the target or action is ambiguous, AI should ask a short clarification instead of inventing a destructive default.
