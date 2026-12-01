# Demo database snapshot

Place **`snapshot.dump`** here as `database/snapshot.dump`. It is **not** in git.

## QA (preferred)

Download **`snapshot.dump`** from [Release qa-snapshot-v1](https://github.com/black-lady-fashion-shop/PoSg-QA-Docker/releases) (black-lady-fashion-shop only).

## Developers (private full source tree)

From a machine with the full PoSg app source: run demo Docker once, then copy `.demo-docker/snapshot.dump` here, or refresh and copy. Publish a new release asset when the demo DB changes.

## Demo SQL patches (in git)

`DemoResourceAccessPatch.sql` and `DemoPhase2EnrichmentSeed.sql` ship in this folder.  
`scripts/start-qa` applies `deployment/*.sql` after the app is healthy.