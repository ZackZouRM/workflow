# Features Page Factory Architecture

## Status

Draft impact map. Confirm before implementation.

## Expected Repository Impact

- `glb_admin`: OMS operator UI for page factory and System Prompt management.
- `yanfa-oms`: page configuration storage, management APIs, AI parse/execute, publish validation, model registry, public page-config read APIs.
- `yanfa-feature-api`: anonymous free execution, IP/device quota, provider calls.
- GlobalGPT site repository, when available: SSR rendering for published feature pages.

## Key Boundaries

- `glb_admin` must not hold provider keys.
- AI parse may preview; writes require explicit confirm and backend validation.
- Navigation content remains owned by the navigation management module; page factory should reference navigation group codes only.
- Feature execution and quota must be validated server-side.

