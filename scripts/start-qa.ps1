# PoSg QA Docker (Windows 10+) — no .NET source; image from qa.env POSG_APP_IMAGE.
[CmdletBinding()]
param([ValidateSet('Start','Stop','Status')][string]$Action='Start',
    [ValidateRange(1024,65535)][int]$Port=18081)
$ErrorActionPreference='Stop'
$root=Resolve-Path (Join-Path $PSScriptRoot '..')
. (Join-Path $root 'Get-PoSgDeploymentSql.ps1')
$state=Join-Path $root '.local-qa-state'
$shared=Join-Path $root 'database'
$envFile=Join-Path $state 'qa.env'
$composeFile=Join-Path $root 'compose.yaml'
$common=@('compose','--env-file',$envFile,'-f',$composeFile)
$env:QA_HTTP_PORT=[string]$Port
$qaUrl="http://localhost:$Port"
function Invoke-QaCompose { & docker @common @args; if($LASTEXITCODE -ne 0){throw 'QA Compose failed.'} }
function Invoke-QaDbSql([string]$SqlPath) {
    Get-Content -LiteralPath $SqlPath -Raw -Encoding UTF8 | & docker @common exec -T db psql -v ON_ERROR_STOP=1 -U postgres -d $script:database
    if($LASTEXITCODE -ne 0){throw "SQL failed: $SqlPath"}
}
function Invoke-QaPhase2Patch {
    $deployment=Join-Path $root 'deployment'
    if(Test-Path -LiteralPath $deployment){
        Get-PoSgDeploymentSql $deployment | ForEach-Object { Invoke-QaDbSql $_.FullName }
    }
    foreach($name in @('DemoResourceAccessPatch.sql','DemoPhase2EnrichmentSeed.sql')){
        $p=Join-Path $shared $name
        if(Test-Path -LiteralPath $p){ Invoke-QaDbSql $p }
    }
    $png=Join-Path $shared 'demo-phase2-catalog.png'
    if(Test-Path -LiteralPath $png){
        $mapping=& docker @common exec -T db psql -U postgres -d $script:database -Atc "SELECT tenant_id::text||'|'||product_id::text FROM product_catalog_images WHERE image_file_name='demo-phase2-catalog.png' LIMIT 1;"
        if($LASTEXITCODE -eq 0 -and -not [string]::IsNullOrWhiteSpace($mapping)){
            $parts=$mapping.Trim() -split '\|',2
            if($parts.Count -eq 2){
                $tenantN=$parts[0].Replace('-','').ToLowerInvariant()
                $productN=$parts[1].Replace('-','').ToLowerInvariant()
                $companyLine=& docker @common exec -T db psql -U postgres -d $script:database -Atc "SELECT company_id::text FROM products WHERE id='$($parts[1])' LIMIT 1;"
                if($LASTEXITCODE -eq 0 -and -not [string]::IsNullOrWhiteSpace($companyLine)){
                    $companyN=$companyLine.Trim().Replace('-','').ToLowerInvariant()
                    Invoke-QaCompose @('cp',$png,'app:/tmp/demo-phase2-catalog.png')
                    $destDir="/app/App_Data/product-catalog-images/$tenantN/$companyN/$productN"
                    $sh="mkdir -p '$destDir' && cp /tmp/demo-phase2-catalog.png '$destDir/demo-phase2-catalog.png' && chown -R app:app /app/App_Data"
                    & docker @common exec -u root -T app sh -c $sh
                }
            }
        }
    }
    $qaEmail=[string]$settings.QA_ADMIN_EMAIL
    if($qaEmail){
        $esc=$qaEmail.Replace("'","''")
        & docker @common exec -T db psql -v ON_ERROR_STOP=1 -U postgres -d $script:database -c "UPDATE identity_users SET must_change_password = false WHERE lower(email) = lower('$esc');" | Out-Null
    }
}
if($Action -ne 'Start'){
    if(!(Test-Path $envFile)){throw 'QA stack not prepared.'}
    if($Action -eq 'Stop'){Invoke-QaCompose @('stop')}else{Invoke-QaCompose @('ps')}
    exit
}
New-Item -ItemType Directory -Force -Path $state | Out-Null
if(!(Test-Path $envFile)){
    function New-Secret { $b=New-Object byte[] 24; [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($b); 'Aa1!'+[BitConverter]::ToString($b).Replace('-','') }
    $example=Join-Path $root 'qa.env.example'
    if(!(Test-Path $example)){throw "Missing $example"}
    Copy-Item $example $envFile
    (Get-Content $envFile) | ForEach-Object {
        if($_ -match '^QA_DB_ADMIN_PASSWORD=change-me'){ "QA_DB_ADMIN_PASSWORD=$((New-Secret))" }
        elseif($_ -match '^QA_DB_APP_PASSWORD=change-me'){ "QA_DB_APP_PASSWORD=$((New-Secret))" }
        elseif($_ -match '^QA_ADMIN_PASSWORD=change-me'){ "QA_ADMIN_PASSWORD=$((New-Secret))" }
        else { $_ }
    } | Set-Content $envFile -Encoding ASCII
}
$settings=@{}; Get-Content $envFile | ForEach-Object { $p=$_ -split '=',2; if($p.Count -eq 2){$settings[$p[0]]=$p[1]} }
$script:database=[string]$settings['QA_DATABASE']
if([string]::IsNullOrWhiteSpace($settings['POSG_APP_IMAGE'])){throw 'Set POSG_APP_IMAGE in qa.env'}
Invoke-QaCompose @('config','--quiet')
Invoke-QaCompose @('up','-d','--wait','db')
$dump=Join-Path $shared 'snapshot.dump'
$restored=Join-Path $state 'restored.flag'
if(!(Test-Path $restored)){
    $tableCount=& docker @common exec -T db psql -U postgres -d $database -Atc "SELECT count(*) FROM information_schema.tables WHERE table_schema='public' AND table_type='BASE TABLE'"
    if($tableCount.Trim() -ne '0'){throw 'QA DB not empty; inspect volume posg-tierb-qa_qa_database'}
    if(!(Test-Path $dump)){throw "Place demo DB at database/snapshot.dump — see database/README.md"}
    Invoke-QaCompose @('cp',$dump,'db:/tmp/PoSg-demo.dump')
    Invoke-QaCompose @('exec','-T','db','pg_restore','--exit-on-error','--no-owner','--no-privileges','-U','postgres','-d',$database,'/tmp/PoSg-demo.dump')
    $dbEsc=$database; $appPw=$settings.QA_DB_APP_PASSWORD.Replace("'","''")
    "CREATE ROLE posg_app LOGIN PASSWORD '$appPw'; GRANT CONNECT ON DATABASE $dbEsc TO posg_app; GRANT USAGE ON SCHEMA public TO posg_app; GRANT SELECT,INSERT,UPDATE,DELETE ON ALL TABLES IN SCHEMA public TO posg_app; GRANT USAGE,SELECT,UPDATE ON ALL SEQUENCES IN SCHEMA public TO posg_app;" | & docker @common exec -T db psql -v ON_ERROR_STOP=1 -U postgres -d $database
    (Get-FileHash $dump -Algorithm SHA256).Hash | Set-Content $restored -Encoding ASCII
}
try {
    Invoke-QaCompose @('pull','app')
} catch {
    $img = [string]$settings['POSG_APP_IMAGE']
    if ($img -and (docker image inspect $img 2>$null)) {
        Write-Warning "Registry pull failed; using local image $img"
    } else { throw }
}
Invoke-QaCompose @('up','-d','--pull','never','app')
$ready=$false
for($i=0;$i -lt 60;$i++){ try{if((Invoke-WebRequest "$qaUrl/health/ready" -UseBasicParsing -TimeoutSec 3).StatusCode -eq 200){$ready=$true;break}}catch{}; Start-Sleep 2 }
if(!$ready){throw 'QA app did not become ready; inspect docker compose logs app.'}
Invoke-QaPhase2Patch
Write-Host "PoSg QA ready: $qaUrl"
Write-Host "Credentials: $envFile (local only; do not commit)"