# PoSg database deployment

Schema is **EF model + idempotent SQL patches** in this folder (not EF migrations).

## Commands (canonical)

From repo root, with a PostgreSQL connection string:

```powershell
# New empty database
.\Sync-PoSgDatabase.ps1 -ConnectionString 'Host=...;Database=...;Username=...;Password=...' -Action install

# Existing database (demo, PoSg_db, production)
.\Sync-PoSgDatabase.ps1 -ConnectionString '...' -Action patch

# Table count smoke check
.\Sync-PoSgDatabase.ps1 -ConnectionString '...' -Action verify
```

Aliases: `Install-PoSgDatabase.ps1` (install), `Patch-PoSgDatabase.ps1` (patch).

Implementation: `tools/PoSg.SchemaInstall` + `PoSgDeploymentSql.cs` (script order matches `Get-PoSgDeploymentSql.ps1`).

## Adding table N+1

1. Entity + `DbSet` + mapping in `PoSgModelBuilderExtensions.cs`
2. New `YourFeatureV1.sql` here (`CREATE TABLE IF NOT EXISTS` …)
3. Run **patch** on every environment that already has data
4. **Docker demo:** `DockerDemo.ps1` applies this folder after startup (via `Get-PoSgDeploymentSql.ps1`)

Do **not** rely on app startup to apply SQL in production.