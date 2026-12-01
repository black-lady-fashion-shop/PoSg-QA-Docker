# Deletes github.com/black-lady-fashion-shop/PoSg-Database (obsolete). Requires delete_repo scope.
$ErrorActionPreference = 'Stop'
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
Write-Host "If this fails, run: gh auth login`ngh auth refresh -h github.com -s delete_repo"
gh repo delete "black-lady-fashion-shop/PoSg-Database" --yes