# Demo database snapshot

Place **`snapshot.dump`** here (`database/snapshot.dump`). It is **not** stored in git (large / environment-specific).

## Obtain a snapshot

1. A .NET developer with the full **PoSg** source repo runs `DockerDemo.ps1` once, then copies:
   - from `PoSg/.demo-docker/snapshot.dump` → this folder, **or**
   - run `Refresh-DemoSnapshot.ps1` in the full repo and copy the output.

2. Or download from a **GitHub Release** asset on the app publish pipeline (when available).

## Demo SQL patches (in git)

`DemoResourceAccessPatch.sql` and `DemoPhase2EnrichmentSeed.sql` ship in this folder.  
`scripts/start-qa` applies `deployment/*.sql` after the app is healthy.