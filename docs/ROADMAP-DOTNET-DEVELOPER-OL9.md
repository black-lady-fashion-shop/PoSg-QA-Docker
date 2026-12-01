# PoSg-QA-Docker — .NET developer & QA roadmap (Oracle Linux 9.8)

**Repository:** [black-lady-fashion-shop/PoSg-QA-Docker](https://github.com/black-lady-fashion-shop/PoSg-QA-Docker)  
**GitHub account:** blackladyfashionshop@gmail.com  
**No .NET source in this repo** — pre-built Docker image + PostgreSQL demo dump.

---

## What this package contains

| Piece | Where |
|-------|--------|
| Docker Compose stack | `compose.yaml`, `scripts/start-qa.sh` |
| Pre-built app image | Release **qa-image-v2** → `posg-qa-image.tar` |
| Demo database | Release **qa-snapshot-v1** → `snapshot.dump` |
| Schema SQL patches | `deployment/*.sql` (applied after app is healthy) |

Developers **run** QA without the solution. They use private full source (e.g. `C:\PoSg`) only to **build and publish** new image releases (Section F).

---

## Oracle Linux 9.8 — one-time host setup

```bash
sudo dnf install -y docker docker-compose-plugin git
sudo systemctl enable --now docker
sudo usermod -aG docker $USER
# Log out and back in for the docker group
docker --version
docker compose version
```

---

## Install steps

### 1. Clone

```bash
git clone https://github.com/black-lady-fashion-shop/PoSg-QA-Docker.git
cd PoSg-QA-Docker
```

### 2. Download release assets

https://github.com/black-lady-fashion-shop/PoSg-QA-Docker/releases

| Release | File | Action |
|---------|------|--------|
| **qa-image-v2** | `posg-qa-image.tar` | Load into Docker |
| **qa-snapshot-v1** | `snapshot.dump` | Copy into repo |

```bash
docker load -i /path/to/posg-qa-image.tar
cp /path/to/snapshot.dump ./database/snapshot.dump
docker images | grep posg-qa
```

### 3. Start

```bash
chmod +x scripts/start-qa.sh
./scripts/start-qa.sh
```

First run: PostgreSQL starts → `pg_restore` of snapshot → app starts → SQL patches.  
Success message: `PoSg QA ready: http://127.0.0.1:18081`

### 4. Stop / status

```bash
./scripts/start-qa.sh Stop
./scripts/start-qa.sh Status
```

---

## URL, port, and login (testing)

| Item | Value |
|------|--------|
| **URL** | **http://127.0.0.1:18081** or **http://localhost:18081** |
| **Port** | **18081** (host) → container **8080** |
| **Binding** | **127.0.0.1** only (not `0.0.0.0`) |
| **App mode** | `SupervisedPilot` |

### Credentials

Created on first start in **`.local-qa-state/qa.env`** (never commit):

```bash
grep -E '^QA_ADMIN_EMAIL=|^QA_ADMIN_PASSWORD=' .local-qa-state/qa.env
```

| Setting | Default / notes |
|---------|------------------|
| **Email** | `qa-tierb@PoSg.local` (unless you change `qa.env.example` before first run) |
| **Password** | Random, generated on first run (e.g. `Aa1!` + hex) |

Use these for sign-in. The snapshot may contain additional demo users; prefer **QA_ADMIN_*** for QA sign-off.

### Health check (no login)

```bash
curl -sf http://127.0.0.1:18081/health/ready && echo OK
```

### Access from another machine (SSH)

```bash
ssh -L 18081:127.0.0.1:18081 user@oracle-linux-host
```

Open **http://localhost:18081** on your laptop.

### Change port

```bash
export QA_HTTP_PORT=18082
./scripts/start-qa.sh
```

---

## QA test checklist

1. Open **http://127.0.0.1:18081**
2. Login with values from `.local-qa-state/qa.env`
3. Run your test plan (SupervisedPilot)
4. Do not share `qa.env` or production-like dumps

---

## .NET developer — publish a new build (private source only)

On Windows with full PoSg tree and Docker:

```powershell
cd C:\PoSg
docker build -t ghcr.io/black-lady-fashion-shop/posg-qa:latest .
docker save ghcr.io/black-lady-fashion-shop/posg-qa:latest -o posg-qa-image.tar
```

On GitHub (**black-lady-fashion-shop**):

1. **PoSg-QA-Docker** → **Releases** → new tag (e.g. `qa-image-v3`)
2. Upload `posg-qa-image.tar`
3. If demo DB changed: new `snapshot.dump` release (e.g. `qa-snapshot-v2`)

Linux/QA update:

```bash
docker load -i posg-qa-image.tar
./scripts/start-qa.sh
```

Optional helper (on dev machine): `developer/publish-app-image.ps1` in the full source tree.

---

## Troubleshooting

| Problem | Fix |
|---------|-----|
| `permission denied` (docker) | `usermod -aG docker`, re-login |
| Missing `snapshot.dump` | Download **qa-snapshot-v1** → `database/` |
| Image not found | `docker load -i posg-qa-image.tar` |
| Port in use | `export QA_HTTP_PORT=18082` |
| App not ready | `docker compose --env-file .local-qa-state/qa.env -f compose.yaml logs app --tail 80` |
| Reset DB | Stop stack, `docker volume rm posg-tierb-qa_qa_database`, delete `.local-qa-state/restored.flag`, start again |

---

## Quick reference card

```text
Repo:     https://github.com/black-lady-fashion-shop/PoSg-QA-Docker
Releases: qa-image-v2 + qa-snapshot-v1
Install:  clone → docker load → cp snapshot → ./scripts/start-qa.sh
URL:      http://127.0.0.1:18081
Login:    .local-qa-state/qa.env (QA_ADMIN_EMAIL / QA_ADMIN_PASSWORD)
```

---

## Related docs

- [INSTALL-QA.md](INSTALL-QA.md) — Windows + Linux install
- [LOAD-APP-IMAGE.md](LOAD-APP-IMAGE.md) — Image load without GHCR
- [../README.md](../README.md) — Repository overview