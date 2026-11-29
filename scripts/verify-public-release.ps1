$ErrorActionPreference = "Stop"

$sites = [ordered]@{
    "Main website" = "https://aimultiagentsys.com/"
    "Buyer website" = "https://bizconnect.aimultiagentsys.com/"
    "Buyer network URL" = "https://bizconnect.aimultiagentsys.com/buyer_coordinator"
    "Buyer manifest" = "https://bizconnect.aimultiagentsys.com/agent-manifest.json"
    "Buyer network JSON" = "https://bizconnect.aimultiagentsys.com/buyer_coordinator.network.json"
    "Buyer links" = "https://bizconnect.aimultiagentsys.com/links.json"
    "Discovery website" = "https://discovery.aimultiagentsys.com/"
    "Discovery network URL" = "https://discovery.aimultiagentsys.com/supplier_discovery"
    "Discovery manifest" = "https://discovery.aimultiagentsys.com/agent-manifest.json"
    "Discovery network JSON" = "https://discovery.aimultiagentsys.com/supplier_discovery.network.json"
    "Discovery action catalogue" = "https://discovery.aimultiagentsys.com/discovered-actions.json"
    "Solutions website" = "https://solutions.aimultiagentsys.com/"
    "Solutions catalogue" = "https://solutions.aimultiagentsys.com/catalogue.json"
    "Solutions OpenAPI" = "https://solutions.aimultiagentsys.com/openapi.json"
    "Value website" = "https://value.aimultiagentsys.com/"
    "Value catalogue" = "https://value.aimultiagentsys.com/catalogue.json"
    "Express website" = "https://express.aimultiagentsys.com/"
    "Express catalogue" = "https://express.aimultiagentsys.com/catalogue.json"
}

$passed = 0
$failed = 0

Write-Host "`n=== PUBLIC ENDPOINT CHECKS ===" -ForegroundColor Cyan

foreach ($entry in $sites.GetEnumerator()) {

    try {
        $response = Invoke-WebRequest `
            -Uri $entry.Value `
            -UseBasicParsing `
            -TimeoutSec 30

        if ($response.StatusCode -ne 200) {
            throw "HTTP $($response.StatusCode)"
        }

        if ($entry.Value.EndsWith(".json")) {
            $response.Content | ConvertFrom-Json | Out-Null
        }

        Write-Host "PASS: $($entry.Key)" -ForegroundColor Green
        $passed++
    }
    catch {
        Write-Host "FAIL: $($entry.Key) - $($_.Exception.Message)" `
            -ForegroundColor Red

        $failed++
    }
}

Write-Host "`n=== PUBLIC PEER POLICY CHECKS ===" -ForegroundColor Cyan

$policies = @(
    @{
        Name = "Buyer Coordinator"
        URL = $sites["Buyer manifest"]
        Peers = @(
            "https://bizconnect.aimultiagentsys.com",
            "https://discovery.aimultiagentsys.com"
        )
    },
    @{
        Name = "Supplier Discovery"
        URL = $sites["Discovery manifest"]
        Peers = @(
            "https://discovery.aimultiagentsys.com",
            "https://solutions.aimultiagentsys.com",
            "https://value.aimultiagentsys.com",
            "https://express.aimultiagentsys.com"
        )
    }
)

foreach ($policy in $policies) {

    try {
        $manifest = Invoke-RestMethod `
            -Uri $policy.URL `
            -TimeoutSec 30

        if ($manifest.peer_policy.mode -ne "closed") {
            throw "Peer policy is not closed"
        }

        $difference = Compare-Object `
            -ReferenceObject $policy.Peers `
            -DifferenceObject @($manifest.allowed_peers)

        if ($difference) {
            throw "Unexpected peer allowlist"
        }

        Write-Host "PASS: $($policy.Name) peer policy" `
            -ForegroundColor Green

        $passed++
    }
    catch {
        Write-Host "FAIL: $($policy.Name) - $($_.Exception.Message)" `
            -ForegroundColor Red

        $failed++
    }
}

Write-Host "`n=== CROSS-SITE LINK CHECK ===" -ForegroundColor Cyan

try {
    $links = Invoke-RestMethod `
        -Uri $sites["Buyer links"] `
        -TimeoutSec 30

    $actual = $links.networks.buyer_coordinator.'/supplier_discovery'

    $expected = "https://discovery.aimultiagentsys.com/supplier_discovery"

    if ($actual -ne $expected) {
        throw "Unexpected supplier discovery link"
    }

    Write-Host "PASS: Buyer-to-Discovery link" -ForegroundColor Green
    $passed++
}
catch {
    Write-Host "FAIL: Cross-site link - $($_.Exception.Message)" `
        -ForegroundColor Red

    $failed++
}

Write-Host "`n=== PUBLIC VERIFICATION SUMMARY ==="
Write-Host "Passed: $passed"
Write-Host "Failed: $failed"
Write-Host "Total: $($passed + $failed)"

if ($failed -gt 0) {
    throw "PUBLIC RELEASE VERIFICATION FAILED"
}

Write-Host "PUBLIC RELEASE VERIFICATION PASSED" `
    -ForegroundColor Green
