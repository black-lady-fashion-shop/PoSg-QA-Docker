# PoSg QA Docker (no .NET source)

**GitHub:** [black-lady-fashion-shop/PoSg-QA-Docker](https://github.com/black-lady-fashion-shop/PoSg-QA-Docker) only — not Fashion010010.

QA installs **pre-built app + demo DB** via Docker on **Windows 10** or **Oracle Linux 9.8+**. No C# source in this repo.

**Full steps:** [docs/INSTALL-QA.md](docs/INSTALL-QA.md)  
**Developer roadmap (Oracle Linux 9.8):** [docs/ROADMAP-DOTNET-DEVELOPER-OL9.md](docs/ROADMAP-DOTNET-DEVELOPER-OL9.md)

| Platform | Start |
|----------|--------|
| Windows 10+ | `powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\start-qa.ps1` |
| Oracle Linux 9.8+ | `chmod +x scripts/start-qa.sh && ./scripts/start-qa.sh` |

Default URL: **http://localhost:18081**. Credentials: `.local-qa-state/qa.env` (local).

## Prerequisites

- Docker Engine + Compose v2
- From [Releases](https://github.com/black-lady-fashion-shop/PoSg-QA-Docker/releases): **qa-image-v2** (`posg-qa-image.tar`) + **qa-snapshot-v1** (`snapshot.dump` → `database/`)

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