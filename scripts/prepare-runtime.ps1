param(
    [string]$OfficialRepo = "",
    [string]$OutputDirectory = ""
)

$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $PSScriptRoot

if (-not $OfficialRepo) {
    $OfficialRepo = Join-Path `
        (Split-Path -Parent $projectRoot) "agentic-web"
}

if (-not $OutputDirectory) {
    $OutputDirectory = Join-Path `
        $projectRoot ".nsdeploy\bizconnect-runtime"
}

$destination = [System.IO.Path]::GetFullPath(
    $OutputDirectory
)

$expectedCommit = "f154be8f43fb6152be221279cada7da6a1e931ea"

$actualCommit = (git -C $OfficialRepo rev-parse HEAD).Trim()

if ($LASTEXITCODE -ne 0 -or $actualCommit -ne $expectedCommit) {
    throw "Official runtime version mismatch. Expected $expectedCommit."
}

$source = Join-Path `
    $OfficialRepo "skills\agentify-website\runtime"

$utf8 = [System.Text.UTF8Encoding]::new($false)

function Replace-Exact {
    param(
        [string]$Content,
        [string]$Old,
        [string]$New
    )

    $Old = $Old.Replace("`r`n", "`n")
    $New = $New.Replace("`r`n", "`n")

    $count = [regex]::Matches(
        $Content,
        [regex]::Escape($Old)
    ).Count

    if ($count -ne 1) {
        throw "Runtime patch anchor mismatch. Found $count matches."
    }

    return $Content.Replace($Old, $New)
}

$runner = (
    Get-Content (Join-Path $source "runner.js") `
        -Raw -Encoding UTF8
).Replace("`r`n", "`n")

$mcp = (
    Get-Content (Join-Path $source "mcp.js") `
        -Raw -Encoding UTF8
).Replace("`r`n", "`n")

$oldRunner = @"
      const client = await ctx.resolveMcp(ref, parentSpan);
      for (const t of await client.listTools(parentSpan)) {
"@

$newRunner = @"
      let client;
      let discoveredTools;

      try {
        client = await ctx.resolveMcp(ref, parentSpan);
        discoveredTools = await client.listTools(parentSpan);
      } catch (err) {
        const message = String(err?.message || "");

        const connectionRefused =
          !err?.code &&
          err?.name === "Error" &&
          message.includes("external MCP unreachable") &&
          /WinError 10061|Errno 111|ECONNREFUSED/i.test(message);

        const transportUnavailable =
          err?.code === "MCP_TRANSPORT_UNAVAILABLE";

        if (!connectionRefused && !transportUnavailable) throw err;

        ctx.trace.note("mcp_discovery_unavailable", {
          parent: parentSpan,
          origin: ctx.displayOrigin,
          peerOrigin: host,
          reason: connectionRefused ? "Supplier MCP connection refused" : "Supplier MCP transport unavailable (network or CORS)"
        });

        continue;
      }

      for (const t of discoveredTools) {
"@

$runner = Replace-Exact $runner $oldRunner $newRunner

$oldMcp = @"
      const resp = await fetch(this.url, { method: "POST", headers, body: JSON.stringify(body) });
"@

$newMcp = @"
      let resp;
      try {
        resp = await fetch(this.url, { method: "POST", headers, body: JSON.stringify(body) });
      } catch (err) {
        if (err instanceof TypeError) {
          const failure = new Error("MCP transport unavailable");
          failure.code = "MCP_TRANSPORT_UNAVAILABLE";
          throw failure;
        }
        throw err;
      }
"@

$mcp = Replace-Exact $mcp $oldMcp $newMcp

$expectedHashes = @{
    "runner.js" = "CCE8D0D9CF6582D375A6239C2D2CC90CA4D028F669E7643269BBA8E608CACAD1"
    "mcp.js" = "47AB050236B8309BC9D43979E4A52A2191EA2F9AF9A8460188E0724934137004"
}

$staging = "$destination.build-check"

if (Test-Path $staging) {
    throw "Runtime staging directory already exists: $staging"
}

New-Item -ItemType Directory `
    -Path $staging -Force | Out-Null

Get-ChildItem $source -Force |
    Copy-Item -Destination $staging -Recurse -Force

[System.IO.File]::WriteAllText(
    (Join-Path $staging "runner.js"),
    $runner,
    $utf8
)

[System.IO.File]::WriteAllText(
    (Join-Path $staging "mcp.js"),
    $mcp,
    $utf8
)

foreach ($file in @("runner.js", "mcp.js")) {

    $path = Join-Path $staging $file

    Get-Content $path -Raw -Encoding UTF8 |
        node --input-type=module --check

    if ($LASTEXITCODE -ne 0) {
        throw "JavaScript validation failed: $file"
    }

    $actualHash = (
        Get-FileHash $path -Algorithm SHA256
    ).Hash

    if ($actualHash -ne $expectedHashes[$file]) {
        throw "Generated runtime hash mismatch: $file. Actual: $actualHash"
    }

    Write-Host "PASS: $file"
    Write-Host "SHA256: $actualHash"
}

if (Test-Path $destination) {

    foreach ($file in @("runner.js", "mcp.js")) {

        $existingHash = (
            Get-FileHash `
                (Join-Path $destination $file) `
                -Algorithm SHA256
        ).Hash

        if ($existingHash -ne $expectedHashes[$file]) {
            throw "Existing runtime differs: $file"
        }
    }

    Remove-Item $staging -Recurse -Force

    Write-Host "Existing runtime matches reproducible build."

} else {

    Move-Item $staging $destination

    Write-Host "New reproducible runtime created."
}

Write-Host "Official runtime commit: $actualCommit"
Write-Host "JavaScript syntax: VALID"
Write-Host "Runtime reproducibility: PASSED"
Write-Host "Runtime directory: $destination"