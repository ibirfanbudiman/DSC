# MyBOS System Settings Plugin

Local NocoBase 2.2.x plugin source for MyBOS administrative navigation.

## Purpose

- Adds a MyBOS System Settings page.
- Provides a Data Source Manager shortcut.
- Keeps route and menu configuration in the Git repository.

## NocoBase v2 routes

NocoBase v2 automatically prefixes client plugin routes with `/v`.

- Custom page: `/v/mybos/system-settings`
- NocoBase settings: `/v/admin/settings`
- Data source manager shortcut: `/v/admin/settings/data-sources`

## Integration status

This is the local source baseline. It is not mounted into the running Docker image yet. NocoBase plugins must be built and registered by a NocoBase source/plugin workspace before enabling them in the container.

The next integration step is to build a custom NocoBase image, install this package, enable it, and verify the route in the `/v/` application shell.
