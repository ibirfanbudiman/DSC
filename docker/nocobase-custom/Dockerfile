# Build this image after the plugin has been packaged to:
# plugins/dist/mybos-system-settings-0.1.0.tgz
FROM nocobase/nocobase:2.2.2-full

COPY plugins/dist/mybos-system-settings-0.1.0.tgz /tmp/mybos-system-settings.tgz

# NocoBase's plugin manager installs and registers the packaged plugin.
RUN yarn pm pull /tmp/mybos-system-settings.tgz

