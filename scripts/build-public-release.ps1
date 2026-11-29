param(
    [string]$OutputDirectory = ""
)

$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $projectRoot

$utf8 = [System.Text.UTF8Encoding]::new($false)

if (-not $OutputDirectory) {
    $OutputDirectory = Join-Path `
        $projectRoot ".nsdeploy\public-release-rebuild"
}

$release = [System.IO.Path]::GetFullPath($OutputDirectory)
$source = Join-Path $release "source"
$bundles = Join-Path $release "bundles"
$runtime = Join-Path $projectRoot ".nsdeploy\bizconnect-runtime"

$buyerOrigin = "https://bizconnect.aimultiagentsys.com"
$discoveryOrigin = "https://discovery.aimultiagentsys.com"
$solutionsOrigin = "https://solutions.aimultiagentsys.com"
$valueOrigin = "https://value.aimultiagentsys.com"
$expressOrigin = "https://express.aimultiagentsys.com"

function Assert-NativeSuccess {
    param([string]$Operation)

    if ($LASTEXITCODE -ne 0) {
        throw "$Operation failed with exit code $LASTEXITCODE"
    }
}

function Write-JsonFile {
    param(
        [string]$Path,
        $Data
    )

    $json = $Data | ConvertTo-Json -Depth 100

    [System.IO.File]::WriteAllText(
        $Path,
        $json,
        $utf8
    )
}

if (Test-Path $release) {
    throw "Output directory already exists: $release"
}

Write-Host "`n=== PREPARE RUNTIME ===" -ForegroundColor Cyan

& (Join-Path $PSScriptRoot "prepare-runtime.ps1")

Write-Host "`n=== PREPARE PUBLIC SOURCE ===" -ForegroundColor Cyan

New-Item -ItemType Directory -Path $source | Out-Null
New-Item -ItemType Directory -Path $bundles | Out-Null

$sourceFiles = @(
    "buyer_coordinator.hocon",
    "supplier_discovery.hocon",
    "sites/buyer_coordinator/layout.html",
    "sites/buyer_coordinator/site.js",
    "sites/buyer_coordinator/theme.css",
    "sites/buyer_coordinator/theme.json",
    "sites/buyer_coordinator/purchase-actions.js",
    "sites/supplier_discovery/layout.html",
    "sites/supplier_discovery/site.js",
    "sites/supplier_discovery/theme.css",
    "sites/supplier_discovery/theme.json"
)

foreach ($relative in $sourceFiles) {
    $from = Join-Path "$projectRoot\agents" $relative
    $to = Join-Path $source $relative

    if (-not (Test-Path $from -PathType Leaf)) {
        throw "Missing source file: $from"
    }

    New-Item -ItemType Directory `
        -Path (Split-Path -Parent $to) `
        -Force | Out-Null

    Copy-Item $from $to
}

$discoveryHocon = Join-Path $source "supplier_discovery.hocon"

$content = Get-Content $discoveryHocon -Raw -Encoding UTF8

$replacements = [ordered]@{
    "http://127.0.0.1:8093/mcp" = "$solutionsOrigin/mcp"
    "http://127.0.0.1:8095/mcp" = "$valueOrigin/mcp"
    "http://127.0.0.1:8097/mcp" = "$expressOrigin/mcp"
}

foreach ($entry in $replacements.GetEnumerator()) {

    if (-not $content.Contains($entry.Key)) {
        throw "Expected MCP URL not found: $($entry.Key)"
    }

    $content = $content.Replace(
        $entry.Key,
        $entry.Value
    )
}

if ($content -match "localhost|127\.0\.0\.1") {
    throw "Local endpoint remains in public supplier HOCON"
}

[System.IO.File]::WriteAllText(
    $discoveryHocon,
    $content,
    $utf8
)

$discoverySite = Join-Path $source "sites\supplier_discovery"
$buyerSite = Join-Path $source "sites\buyer_coordinator"

$actionLock = Join-Path $discoverySite "discovered-actions.json"

$discoveryBundle = Join-Path $bundles "supplier_discovery"
$buyerBundle = Join-Path $bundles "buyer_coordinator"

Write-Host "`n=== BUILD SUPPLIER DISCOVERY ===" -ForegroundColor Cyan

python -m nsdeploy "$discoveryHocon" `
    --port 8101 `
    --out "$discoveryBundle" `
    --site-dir "$discoverySite" `
    --runtime-dir "$runtime" `
    --site-url "$discoveryOrigin" `
    --action-site "$solutionsOrigin" `
    --action-spec "$solutionsOrigin/openapi.json" `
    --action-lock "$actionLock" `
    --action-refresh `
    --action-allow "get_catalogue_json_6b83eca1" `
    --action-caller-origin "$buyerOrigin" `
    --static-bundle `
    --no-serve

Assert-NativeSuccess "Supplier Discovery build"

Write-Host "`n=== BUILD BUYER COORDINATOR ===" -ForegroundColor Cyan

python -m nsdeploy "$source/buyer_coordinator.hocon" `
    --port 8100 `
    --out "$buyerBundle" `
    --site-dir "$buyerSite" `
    --runtime-dir "$runtime" `
    --site-url "$buyerOrigin" `
    --actions "$buyerSite/purchase-actions.js" `
    --link "/supplier_discovery=$discoveryOrigin/supplier_discovery" `
    --static-bundle `
    --no-serve

Assert-NativeSuccess "Buyer Coordinator build"

Write-Host "`n=== APPLY PUBLIC PEER POLICIES ===" -ForegroundColor Cyan

$policies = @(
    @{
        Directory = $buyerBundle
        Peers = @(
            $buyerOrigin,
            $discoveryOrigin
        )
    },
    @{
        Directory = $discoveryBundle
        Peers = @(
            $discoveryOrigin,
            $solutionsOrigin,
            $valueOrigin,
            $expressOrigin
        )
    }
)

foreach ($policy in $policies) {

    $manifestPath = Join-Path `
        $policy.Directory "agent-manifest.json"

    $manifest = Get-Content `
        $manifestPath -Raw -Encoding UTF8 |
        ConvertFrom-Json

    $manifest | Add-Member `
        -NotePropertyName "peer_policy" `
        -NotePropertyValue ([ordered]@{
            mode = "closed"
            note = "Declared peer allowlist; remote calls require user consent."
        }) -Force

    $manifest | Add-Member `
        -NotePropertyName "allowed_peers" `
        -NotePropertyValue $policy.Peers `
        -Force

    Write-JsonFile $manifestPath $manifest

    Write-Host "PASS: $manifestPath"
}

Write-Host "`n=== VALIDATE GENERATED FILES ===" -ForegroundColor Cyan

foreach ($bundle in @($buyerBundle, $discoveryBundle)) {

    $required = @(
        "index.html",
        "agent-manifest.json",
        "links.json",
        "agent-mcp.json",
        "action-bridge.html",
        "runtime/index.js",
        "runtime/engine.js",
        "runtime/runner.js",
        "runtime/mcp.js",
        ".well-known/nsdeploy.json"
    )

    foreach ($file in $required) {
        if (-not (Test-Path (Join-Path $bundle $file))) {
            throw "Missing generated file: $bundle/$file"
        }
    }

    foreach ($file in @("engine.js", "runner.js", "mcp.js")) {

        $expected = (
            Get-FileHash (Join-Path $runtime $file)
        ).Hash

        $actual = (
            Get-FileHash (Join-Path "$bundle/runtime" $file)
        ).Hash

        if ($actual -ne $expected) {
            throw "Runtime integrity failure: $bundle/$file"
        }
    }
}

$files = Get-ChildItem $bundles -Recurse -Force -File

foreach ($file in $files) {

    if ($file.Name -match "^\.env($|\.)|\.pem$|\.key$|\.pyc$") {
        throw "Prohibited release file: $($file.FullName)"
    }

    if ($file.Extension -eq ".json") {
        Get-Content $file.FullName -Raw -Encoding UTF8 |
            ConvertFrom-Json | Out-Null
    }

    if ($file.Extension -in @(".js", ".mjs")) {

        Get-Content $file.FullName -Raw -Encoding UTF8 |
            node --input-type=module --check

        Assert-NativeSuccess "Syntax check: $($file.Name)"
    }

    if ($file.Extension -in @(".js", ".mjs", ".json", ".html", ".css")) {

        $text = Get-Content $file.FullName -Raw -Encoding UTF8

        if ($text -match 'sk-[A-Za-z0-9_-]{20,}|AIza[A-Za-z0-9_-]{35}|-----BEGIN [A-Z ]*PRIVATE KEY-----|(?:AKIA|ASIA)[A-Z0-9]{16}') {
            throw "Possible credential detected: $($file.FullName)"
        }
    }
}

Write-Host "`n=== CREATE RELEASE ARCHIVE ===" -ForegroundColor Cyan

$archive = Join-Path $release "bizconnect-public-release.tar.gz"

tar -czf "$archive" -C "$bundles" `
    buyer_coordinator supplier_discovery

Assert-NativeSuccess "Release archive creation"

$hash = (Get-FileHash $archive -Algorithm SHA256).Hash

[System.IO.File]::WriteAllText(
    "$archive.sha256",
    "$($hash.ToLowerInvariant())  bizconnect-public-release.tar.gz`n",
    $utf8
)

Write-Host "`n=== PUBLIC BUILD COMPLETE ===" -ForegroundColor Green

Write-Host "Release directory: $release"
Write-Host "Archive: $archive"
Write-Host "SHA256: $hash"
Write-Host "Bundle files: $($files.Count)"
Write-Host "PUBLIC RELEASE BUILD PASSED"
