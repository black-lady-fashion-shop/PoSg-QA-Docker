# PoSg QA Docker (no .NET source)

For **QA / UAT**: run the PoSg web app in Docker using a **pre-built container image** only.  
No C# source, no `docker build` in this repo.

| Platform | Command |
|----------|---------|
| **Windows 10+** | `powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\start-qa.ps1` |
| **Oracle Linux 9.8+** | `chmod +x scripts/start-qa.sh && ./scripts/start-qa.sh` |

Default URL: **http://localhost:18081** (SupervisedPilot). Login email/password: generated in `.local-qa-state/qa.env`.

## Prerequisites

- Docker Engine + Compose v2 (`docker compose`)
- `database/snapshot.dump` (see `database/README.md`)
- Pull access to **`POSG_APP_IMAGE`** in `qa.env` (default: `ghcr.io/black-lady-fashion-shop/posg-qa:latest`)

```bash
# Once per machine (GitHub token with read:packages)
echo $GITHUB_TOKEN | docker login ghcr.io -u black-lady-fashion-shop --password-stdin
```

## First run

```powershell
copy qa.env.example .local-qa-state\qa.env   # optional — start-qa.ps1 auto-creates from example
# place snapshot:
copy \\path\to\snapshot.dump database\snapshot.dump
.\scripts\start-qa.ps1
```

## Stop / status

```powershell
.\scripts\start-qa.ps1 -Action Stop
.\scripts\start-qa.ps1 -Action Status
```

```bash
./scripts/start-qa.sh Stop
./scripts/start-qa.sh Status
```

## .NET developers: publish the QA image

From the **full PoSg source** checkout (not this repo):

```powershell
.\developer\publish-app-image.ps1
```

That builds from `Dockerfile` in the app repo and pushes `ghcr.io/black-lady-fashion-shop/posg-qa:latest`.

## Repo layout

- `compose.yaml` — Postgres 16 + app (image pull only)
- `deployment/` — idempotent SQL patches (schema)
- `database/` — demo patch SQL + local `snapshot.dump`
- `scripts/` — start/stop for Windows and Linux