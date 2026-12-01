# Run from private full PoSg SOURCE tree (e.g. C:\PoSg). Publish to black-lady-fashion-shop Releases only — not Fashion010010.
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

# GHCR push needs write:packages — gh auth refresh -h github.com -s write:packages
$cred = echo "protocol=https`nhost=github.com`n" | git credential fill | Out-String
if ($cred -match 'password=(.+)') {
    $Matches[1].Trim() | docker login ghcr.io -u $GitHubUser --password-stdin | Out-Null
} else {
    Write-Host "Log in: gh auth refresh -s write:packages; docker login ghcr.io -u $GitHubUser"
}
docker push $Image
if ($LASTEXITCODE -ne 0) { throw 'docker push failed' }
Write-Host "Published $Image — QA team can set POSG_APP_IMAGE in qa.env"