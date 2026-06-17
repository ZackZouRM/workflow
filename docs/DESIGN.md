# OMS Design Guide

This file defines durable design principles for OMS and GlobalGPT operational tools. Requirement-specific designs belong in `docs/requirements/<slug>/design.md`.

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

