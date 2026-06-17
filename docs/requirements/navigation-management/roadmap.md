# OMS Roadmap

## Navigation Management v1

Goal: let operators manage GlobalGPT top and bottom navigation content through OMS, with both manual editing and AI-assisted batch editing.

### v0.1 Spec And Data Model

- Finalize requirement spec.
- Define `nav_categories` and `nav_items`.
- Define public query response schema.
- Define AI operation schema.

### v0.2 Backend Manual APIs

- Public navigation query API.
- Category management APIs.
- Item management APIs.
- Position parsing and insert-shift behavior.

### v0.3 Management UI

- Add `顶导/底导管理` under SEO management.
- Support top/bottom filtering.
- Support category management.
- Support item table editing.

### v0.4 AI Parse

- Build prompt and request body.
- Send current database snapshot and current session history.
- Parse strict JSON response.
- Retry invalid/timeout responses up to 3 times.

### v0.5 AI Execute

- Validate operation plans.
- Execute all operations in one transaction.
- Roll back all changes if any operation fails.
- Return latest navigation snapshot.

### v0.6 Verification

- Verify manual management.
- Verify public read API.
- Verify AI clarify, preview, and execute flows.
- Verify production-risk scenarios.
