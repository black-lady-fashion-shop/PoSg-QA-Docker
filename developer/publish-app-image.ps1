# Run from full PoSg SOURCE repo root (contains Dockerfile + src/). Pushes GHCR image for QA repo.
[CmdletBinding()]
param(
    [string]$SourceRoot = 'C:\PoSg',
    [string]$Image = 'ghcr.io/black-lady-fashion-shop/posg-qa:latest',
    [string]$GitHubUser = 'black-lady-fashion-shop'
)
$ErrorActionPreference = 'Stop'
$dockerfile = Join-Path $SourceRoot 'Dockerfile'
if (!(Test-Path -LiteralPath $dockerfile)) { throw "Missing Dockerfile under $SourceRoot" }

Write-Host "Building $Image from $SourceRoot ..."
Push-Location $SourceRoot
try {
    docker build -t $Image .
    if ($LASTEXITCODE -ne 0) { throw 'docker build failed' }
}
finally { Pop-Location }

$cred = @"
protocol=https
host=ghcr.io

"@ | git credential fill 2>$null
if (-not $cred) {
    Write-Host "Log in: docker login ghcr.io -u $GitHubUser"
}
docker push $Image
if ($LASTEXITCODE -ne 0) { throw 'docker push failed' }
Write-Host "Published $Image — QA team can set POSG_APP_IMAGE in qa.env"