# Features Page Factory Design

## Plain-Language Summary

Operators should be able to create and manage GlobalGPT feature pages from OMS, with AI drafting structured page configuration and operators confirming before publish.

## Design Status

Draft. The current source of truth is `spec.md`; implementation has not started from this reorganized workspace.

## Design Areas To Confirm Before Coding

- OMS entry points and Chinese menu names.
- AI create/edit flow: chat, preview, inline edit, confirm, draft save, publish.
- Page configuration JSON schema and module schemas.
- SSR rendering behavior for GlobalGPT feature pages.
- Anonymous free trial behavior and quota rules.
- Model registry and provider execution boundary.
- System Prompt management location and permissions.
- Release SQL, permissions, runtime variables, and rollback plan.

