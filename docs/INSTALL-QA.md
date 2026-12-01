# PoSg QA install (no source code)

**Account / repo:** [black-lady-fashion-shop/PoSg-QA-Docker](https://github.com/black-lady-fashion-shop/PoSg-QA-Docker)  
**Email:** blackladyfashionshop@gmail.com (GitHub login for releases only)

QA gets a **pre-built app** (Docker image) + **demo database** (PostgreSQL dump). No .NET source, no `docker build`.

---

## 1. Prerequisites

| | Windows 10+ | Oracle Linux 9.8+ |
|---|-------------|-------------------|
| Docker | Docker Desktop (Linux containers) | `docker` + `docker compose` plugin |
| Git | optional (clone below) | `git` optional |
| Ports | Default **18081** on `127.0.0.1` | same |

---

## 2. Get the repo

```bash
git clone https://github.com/black-lady-fashion-shop/PoSg-QA-Docker.git
cd PoSg-QA-Docker
```

Or download ZIP from GitHub.

---

## 3. Download app image + DB (Releases)

From [Releases](https://github.com/black-lady-fashion-shop/PoSg-QA-Docker/releases):

| Asset | Use |
|-------|-----|
| **qa-image-v2** → `posg-qa-image.tar` | App (no source) |
| **qa-snapshot-v1** → `snapshot.dump` | Demo DB seed |

**Windows (PowerShell):**

```powershell
# Example: after downloading into $dl folder
docker load -i "$dl\posg-qa-image.tar"
Copy-Item "$dl\snapshot.dump" .\database\snapshot.dump
```

**Oracle Linux:**

```bash
docker load -i posg-qa-image.tar
cp snapshot.dump database/snapshot.dump
```

---

## 4. Start stack

**Windows:**

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\start-qa.ps1
```

**Oracle Linux:**

```bash
chmod +x scripts/start-qa.sh
./scripts/start-qa.sh
```

Open **http://localhost:18081**. Login email/password are in `.local-qa-state/qa.env` (created on first run; do not commit).

---

## 5. Stop / status

```powershell
.\scripts\start-qa.ps1 -Action Stop
.\scripts\start-qa.ps1 -Action Status
```

```bash
./scripts/start-qa.sh Stop
./scripts/start-qa.sh Status
```

---

## 6. .NET developers (private `C:\PoSg` only)

Rebuild and publish a new **release** when the app changes (not pushed as source to black-lady):

1. `docker build` in full PoSg tree (has `Dockerfile`).
2. `docker save` → attach to new GitHub Release on **PoSg-QA-Docker** (see `developer/publish-app-image.ps1` notes).

Do **not** use other GitHub accounts for this QA bundle.