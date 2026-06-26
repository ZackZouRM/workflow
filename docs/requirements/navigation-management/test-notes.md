# Navigation Management Test Notes

See `tasks.md` for the detailed historical verification notes.

## Important Verification Areas

- Public `GET /oms-api/navigation` behavior by `type` and `groupCode`.
- OMS group, column, and item CRUD.
- Cascading delete from group to columns/items and from column to items.
- AI parse, preview, material plan expansion, and transaction execution.
- Menu and action permission nodes.
- Role binding with a non-super-admin account.
- Frontend static bundle deployment for `/seoManage/navigation`.

## Remaining Notes

When re-verifying in any shared environment, record the frontend URL, API base URL, backend deployment, database, role, and account used.

