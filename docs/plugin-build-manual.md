# Manual Build Guide — MyBOS NocoBase Plugin

Use this guide when the local machine has network access and the NocoBase source workspace is not yet available.

## 1. Prepare a separate build workspace

Do not clone NocoBase into the running MyBOS project directory.

```powershell
cd "C:\Users\Habib Rahadian\Documents\Codex\2026-12-20"
git clone --branch v2.2.2 https://github.com/nocobase/nocobase.git nocobase-2.2.2-source
cd .\nocobase-2.2.2-source
```

If the repository does not contain a `v2.2.2` tag, use the matching 2.2.2 release tag shown by GitHub.

## 2. Copy the plugin source

```powershell
New-Item -ItemType Directory -Force .\packages\plugins\@dsc | Out-Null
Copy-Item -Recurse -Force `
  "C:\Users\Habib Rahadian\Documents\Codex\2026-12-20\kamu-adalah-seorang-ahli-dan-master-2\plugins\mybos-system-settings" `
  .\packages\plugins\@dsc\mybos-system-settings
```

## 3. Install dependencies

The NocoBase repository uses pnpm/yarn workspace tooling. Use the package-manager version declared by the cloned repository.

```powershell
pnpm install
```

## 4. Build and package the plugin

```powershell
pnpm build @dsc/mybos-system-settings --tar
```

If the repository requires Yarn instead:

```powershell
yarn install
yarn build @dsc/mybos-system-settings --tar
```

The expected artifact is a `.tgz` file under the NocoBase `storage/tar` directory. Copy it to the MyBOS project:

```powershell
New-Item -ItemType Directory -Force `
  "C:\Users\Habib Rahadian\Documents\Codex\2026-12-20\kamu-adalah-seorang-ahli-dan-master-2\plugins\dist" | Out-Null
Copy-Item .\storage\tar\*.tgz `
  "C:\Users\Habib Rahadian\Documents\Codex\2026-12-20\kamu-adalah-seorang-ahli-dan-master-2\plugins\dist\mybos-system-settings-0.1.0.tgz"
```

## 5. Build the custom image

From the MyBOS project directory:

```powershell
cd "C:\Users\Habib Rahadian\Documents\Codex\2026-12-20\kamu-adalah-seorang-ahli-dan-master-2"
docker build -f docker\nocobase-custom\Dockerfile -t dsc-mybos-app:2.2.2-mybos .
```

## 6. Test in a controlled local restart

Before replacing the running image, save the current compose file:

```powershell
Copy-Item .\docker-compose.yml .\docker-compose.before-plugin.yml
```

Change only the `mybos-app` image:

```yaml
image: dsc-mybos-app:2.2.2-mybos
```

Then restart only the application service:

```powershell
docker compose up -d mybos-app
docker compose logs --tail=200 mybos-app
```

Do not remove the PostgreSQL volume. The database is not recreated by this process.

## 7. Verify the plugin

Open the modern NocoBase application shell:

```text
http://localhost:13000/v/admin
```

Verify the custom page:

```text
http://localhost:13000/v/mybos/system-settings
```

If the plugin is installed but disabled, enable it from the NocoBase plugin manager, then restart `mybos-app`.
