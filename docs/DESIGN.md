# OMS Design Guide

This file defines durable design principles for OMS and GlobalGPT operational tools. Requirement-specific designs belong in `docs/requirements/<slug>/design.md` and, when there is visible UI, `docs/requirements/<slug>/design-preview.html`.

## Audience

The primary collaborator is a technical product owner, and many OMS users are operators. Design proposals should be readable in plain language before technical details, while still giving enough API, data, and rollout detail for product decisions.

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

When the requirement includes a page, visible workflow, or user-facing component, also create `design-preview.html`.

The HTML preview is for visual confirmation. It should:

- Be a standalone static HTML file that can be opened locally.
- Include basic colors, spacing, typography, and layout.
- Show representative local UI pieces, such as filters, tabs, table rows, forms, drawers, cards, toolbars, preview panels, or empty/error/success states.
- Use realistic labels and sample content from the requirement, while keeping examples clearly non-binding unless confirmed.
- Be readable and scannable for a non-developer.
- Avoid hiding important behavior in prose only; the key workflow should be visible in the mock.

For a visible page in an existing product, the preview must be repository-grounded and visually faithful to that product. Before drawing the preview:

- Inspect the target repository's current route, application shell, shared header/sidebar, layout widths, typography, spacing, color tokens, breakpoints, component states, and relevant reusable assets.
- Treat the existing implementation as the visual source of truth. Reuse its real shell and established component patterns instead of inventing a parallel design system or a generic marketing-page layout.
- Use real project assets and representative current data where practical. Use placeholders only for genuinely missing content, label them clearly, and do not let placeholders determine a permanent business rule.
- Record in `design.md` which existing pages, components, and assets were used as references, together with any intentional visual deviation that needs user approval.
- Render the standalone preview in a browser at the representative desktop viewport and any in-scope responsive viewport, then compare it with the current product before asking the user to review it.

High fidelity here means that the user can judge the proposed page as a credible extension of the current product: shell, density, hierarchy, card behavior, media treatment, and important states should all be visibly representative. Production data wiring and complete business logic may remain mocked at this stage.

The HTML preview does not need:

- A real backend connection.
- Complete routing.
- Full production interaction.
- Final production-level polish for states that are outside the proposal, as long as the in-scope page and core states meet the repository-grounded fidelity standard above.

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
