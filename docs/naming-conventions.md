# MyBOS Database Naming Convention

MyBOS tables use application-specific names to avoid collisions with NocoBase system tables.

## Rules

- Custom MyBOS tables use a descriptive name and must not use NocoBase reserved/system names.
- The MyBOS role table is `mybos_roles`, not `roles`.
- NocoBase system tables remain owned and managed by NocoBase.
- New MyBOS tables must be checked against NocoBase system collections before being added.
- Database views use the `v_` prefix.

## Known reserved names

Avoid names such as `roles`, `users`, `permissions`, `system_settings`, `applications`, `collections`, `fields`, and `menus` for custom MyBOS tables.
