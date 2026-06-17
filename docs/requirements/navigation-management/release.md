# Navigation Management Release Notes

## Summary

OMS navigation management adds configurable top and bottom navigation groups with manual and AI-assisted editing.

## Permission Matrix

| Action | Backend permission | sys_menu node | Role binding included? |
| --- | --- | --- | --- |
| Page/list | `seo:navigation:list` | Page menu `顶导/底导管理` | Manual unless explicitly confirmed |
| Query detail | `seo:navigation:query` | Button/action node | Manual unless explicitly confirmed |
| Add | `seo:navigation:add` | Button/action node | Manual unless explicitly confirmed |
| Edit | `seo:navigation:edit` | Button/action node | Manual unless explicitly confirmed |
| Delete | `seo:navigation:remove` | Button/action node | Manual unless explicitly confirmed |
| AI parse/execute | `seo:navigation:ai` | Button/action node | Manual unless explicitly confirmed |

## Release Checks

- Confirm schema tables exist: `nav_groups`, `nav_columns`, `nav_items`.
- Confirm menu and action permission nodes exist under the expected parent.
- Confirm intended roles are bound if role binding is in scope.
- Confirm production frontend bundle contains the `/seoManage/navigation` route.
- Confirm AI key and model are configured in the backend runtime when AI is enabled.

## SQL

SQL files for any future release should live under `sql/` and separate schema, menu/permission, seed data, and rollback where practical.

