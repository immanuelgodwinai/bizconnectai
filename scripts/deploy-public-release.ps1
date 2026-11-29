param(
    [string]$ReleaseDirectory = "",
    [string]$Server = "189.72.186.43",
    [string]$User = "masadmin",
    [string]$SshKey = ""
)

$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $PSScriptRoot

if (-not $ReleaseDirectory) {
    $ReleaseDirectory = Join-Path `
        $projectRoot ".nsdeploy\public-release-rebuild"
}

if (-not $SshKey) {
    $SshKey = Join-Path `
        $env:USERPROFILE ".ssh\masadmin_vps"
}

$archive = Join-Path `
    $ReleaseDirectory "bizconnect-public-release.tar.gz"

$checksum = "$archive.sha256"

foreach ($file in @($archive, $checksum, $SshKey)) {
    if (-not (Test-Path $file -PathType Leaf)) {
        throw "Required file missing: $file"
    }
}

$expected = (
    (Get-Content $checksum -Raw).Trim() -split "\s+"
)[0].ToLowerInvariant()

$actual = (
    Get-FileHash $archive -Algorithm SHA256
).Hash.ToLowerInvariant()

if ($actual -ne $expected) {
    throw "Local release checksum mismatch"
}

Write-Host "PASS: Local archive checksum verified"

$target = "$User@$Server"
$releaseId = Get-Date -Format "yyyyMMdd-HHmmss"
$remoteDir = "bizconnect-public-release/releases/$releaseId"

ssh -o IdentitiesOnly=yes -i "$SshKey" "$target" `
    "umask 077 && mkdir -p '$remoteDir'"

if ($LASTEXITCODE -ne 0) {
    throw "Remote directory creation failed"
}

scp -o IdentitiesOnly=yes -i "$SshKey" `
    "$archive" "$checksum" "${target}:$remoteDir/"

if ($LASTEXITCODE -ne 0) {
    throw "Release transfer failed"
}

ssh -o IdentitiesOnly=yes -i "$SshKey" "$target" `
    "cd '$remoteDir' && sha256sum -c bizconnect-public-release.tar.gz.sha256"

if ($LASTEXITCODE -ne 0) {
    throw "Remote checksum verification failed"
}

Write-Host "`n=== RELEASE TRANSFER COMPLETE ==="
Write-Host "Release ID: $releaseId"
Write-Host "Remote directory: $remoteDir"
Write-Host "SHA256: $actual"
Write-Host "Live deployment unchanged"
Write-Host "PUBLIC RELEASE TRANSFER PASSED"
