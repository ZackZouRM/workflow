# Navigation Management Design

## Plain-Language Summary

Operators manage GlobalGPT top and bottom navigation data in OMS. The structure is group, column, and item. A frontend page selects one group by `groupCode` and receives ordered columns and links.

## User Experience

The page is placed under `SEO信息配置` with the Chinese menu name `顶导/底导管理`.

The page keeps top and bottom navigation management together. Top and bottom can be switched by tabs or a filter; the operator should not need to open two unrelated pages.

The group area supports:

- View group ID.
- Add group.
- Rename group.
- Edit group code.
- Delete group with confirmation.

The column area supports:

- View columns under the selected group.
- Add column.
- Edit column name and sort order.
- Delete column with confirmation.

The item area supports:

- View links under the selected column.
- Add item.
- Edit item name, URL, and sort order.
- Delete item with confirmation.

The AI assistant panel should present parsed changes as readable text and require explicit confirmation before execution.

## Data Design

Use the final three-level structure:

- Group: `id`, `type`, `name`, `code`.
- Column: `id`, `groupId`, `name`, `sortOrder`.
- Item: `id`, `columnId`, `name`, `url`, `sortOrder`.

Group ID is visible for precise operator identification. Group sort order is not needed in v1.

## Permission Design

Page permission:

- `seo:navigation:list`

Action permissions:

- `seo:navigation:query`
- `seo:navigation:add`
- `seo:navigation:edit`
- `seo:navigation:remove`
- `seo:navigation:ai`

Release SQL must create the page menu and action permission nodes. Role binding is a separate shared-environment change and requires confirmation.

## AI Design

AI parse is chat-style and returns a reply plus preview operations or a clarification. AI execute validates the confirmed operation plan and writes in one transaction.

For large pasted materials, backend deterministic parsing and material-plan expansion should avoid forcing the model to output every link one by one.

