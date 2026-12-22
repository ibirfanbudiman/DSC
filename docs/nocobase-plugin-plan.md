# NocoBase Plugin Integration Plan

The current NocoBase instance is version 2.2.2. Its modern client-v2 routes use the `/v/` prefix. The local plugin source is located at `plugins/mybos-system-settings`.

## Local validation sequence

1. Build the plugin in a NocoBase plugin development workspace.
2. Register the plugin package with the NocoBase application.
3. Enable the plugin through the NocoBase plugin manager.
4. Restart the application.
5. Verify `/v/mybos/system-settings`.
6. Verify the links to `/v/admin/settings` and the Data Source Manager.
7. Only after validation, create a pinned custom Docker image.

## Current packaging scaffold

The custom image scaffold is at `docker/nocobase-custom/Dockerfile`. It intentionally requires a packaged `.tgz` plugin artifact. This prevents a broken source mount from replacing the working NocoBase container.

## Important

Do not mount the source directory directly into `/app/nocobase/plugins` and assume it is enabled. NocoBase needs the plugin package to be built and registered. The running application will remain unchanged until that integration step is explicitly completed.
