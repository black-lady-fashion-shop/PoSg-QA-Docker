# Load the PoSg QA app image (without GHCR)

1. Download **`posg-qa-image.tar`** from [Releases](https://github.com/black-lady-fashion-shop/PoSg-QA-Docker/releases/tag/qa-image-v1).
2. `docker load -i posg-qa-image.tar`
3. Run `scripts/start-qa.ps1` or `start-qa.sh`.