#!/usr/bin/env bash

set -Eeuo pipefail

RELEASE_ID="${1:?Usage: deploy-public-release.sh RELEASE_ID}"

if [[ ! "$RELEASE_ID" =~ ^[0-9]{8}-[0-9]{6}$ ]]; then
    echo "Invalid release ID"
    exit 1
fi

RELEASE="$HOME/bizconnect-public-release/releases/$RELEASE_ID"
ARCHIVE="$RELEASE/bizconnect-public-release.tar.gz"
WEBROOT="/var/www/aimultiagentsys"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="/var/backups/mas-release-$STAMP"

STAGING="$(mktemp -d)"
PUBLISHING=0

cleanup() {
    rm -rf -- "$STAGING"
}

rollback() {
    local status=$?

    trap - ERR
    set +e

    if [[ "$PUBLISHING" == "1" ]]; then
        echo "PUBLICATION FAILED - RESTORING BACKUP"

        local restore_failed=0

        for site in bizconnect discovery; do
            sudo rsync -a --delete \
                "$BACKUP/$site/" "$WEBROOT/$site/" \
                || restore_failed=1
        done

        if [[ "$restore_failed" == "0" ]]; then
            echo "ROLLBACK COMPLETED"
        else
            echo "ROLLBACK FAILED - MANUAL RECOVERY REQUIRED"
        fi

        echo "Backup: $BACKUP"
    fi

    exit "$status"
}

trap cleanup EXIT
trap rollback ERR

echo "=== VERIFY RELEASE ==="

command -v rsync >/dev/null
sudo -v
sudo nginx -t
systemctl is-active --quiet nginx

cd "$RELEASE"
sha256sum -c bizconnect-public-release.tar.gz.sha256

echo "=== VALIDATE ARCHIVE ==="

python3 - "$ARCHIVE" <<'PY'
import sys
import tarfile
from pathlib import PurePosixPath

with tarfile.open(sys.argv[1], "r:gz") as archive:
    for item in archive.getmembers():
        path = PurePosixPath(item.name)

        assert not path.is_absolute(), item.name
        assert ".." not in path.parts, item.name
        assert path.parts[0] in {
            "buyer_coordinator",
            "supplier_discovery"
        }, item.name
        assert item.isfile() or item.isdir(), item.name

print("PASS: Archive structure")
PY

tar -xzf "$ARCHIVE" -C "$STAGING"

echo "=== VALIDATE BUNDLES ==="

python3 - "$STAGING" <<'PY'
import json
import sys
from pathlib import Path

root = Path(sys.argv[1])

expected = {
    "buyer_coordinator": {
        "https://bizconnect.aimultiagentsys.com",
        "https://discovery.aimultiagentsys.com"
    },
    "supplier_discovery": {
        "https://discovery.aimultiagentsys.com",
        "https://solutions.aimultiagentsys.com",
        "https://value.aimultiagentsys.com",
        "https://express.aimultiagentsys.com"
    }
}

for network, peers in expected.items():
    bundle = root / network

    required = [
        "index.html",
        "agent-manifest.json",
        "links.json",
        f"{network}.network.json",
        "runtime/index.js",
        "runtime/engine.js",
        "runtime/runner.js",
        "runtime/mcp.js",
        "action-bridge.html"
    ]

    if network == "buyer_coordinator":
        required.append("actions.js")
    else:
        required.append("discovered-actions.json")

    for name in required:
        assert (bundle / name).is_file(), name

    manifest = json.loads(
        (bundle / "agent-manifest.json").read_text()
    )

    assert manifest["peer_policy"]["mode"] == "closed"
    assert set(manifest["allowed_peers"]) == peers

    for path in bundle.rglob("*.json"):
        json.loads(path.read_text(encoding="utf-8-sig"))

    print(f"PASS: {network}")

print("BUNDLE VALIDATION PASSED")
PY

echo "=== BACK UP LIVE WEBSITES ==="

sudo mkdir -p "$BACKUP"

sudo cp -a "$WEBROOT/bizconnect" "$BACKUP/"
sudo cp -a "$WEBROOT/discovery" "$BACKUP/"

echo "Backup: $BACKUP"

echo "=== PUBLISH RELEASE ==="

PUBLISHING=1

sudo rsync -a --delete \
    "$STAGING/buyer_coordinator/" \
    "$WEBROOT/bizconnect/"

sudo rsync -a --delete \
    "$STAGING/supplier_discovery/" \
    "$WEBROOT/discovery/"

for site in bizconnect discovery; do
    sudo chown -R masadmin:www-data "$WEBROOT/$site"

    sudo find "$WEBROOT/$site" \
        -type d -exec chmod 755 {} +

    sudo find "$WEBROOT/$site" \
        -type f -exec chmod 644 {} +
done

echo "=== VERIFY PUBLIC ENDPOINTS ==="

urls=(
    "https://aimultiagentsys.com/"
    "https://bizconnect.aimultiagentsys.com/"
    "https://bizconnect.aimultiagentsys.com/buyer_coordinator"
    "https://bizconnect.aimultiagentsys.com/agent-manifest.json"
    "https://bizconnect.aimultiagentsys.com/buyer_coordinator.network.json"
    "https://bizconnect.aimultiagentsys.com/links.json"
    "https://discovery.aimultiagentsys.com/"
    "https://discovery.aimultiagentsys.com/supplier_discovery"
    "https://discovery.aimultiagentsys.com/agent-manifest.json"
    "https://discovery.aimultiagentsys.com/supplier_discovery.network.json"
    "https://discovery.aimultiagentsys.com/discovered-actions.json"
    "https://solutions.aimultiagentsys.com/"
    "https://solutions.aimultiagentsys.com/catalogue.json"
    "https://solutions.aimultiagentsys.com/openapi.json"
    "https://value.aimultiagentsys.com/"
    "https://value.aimultiagentsys.com/catalogue.json"
    "https://express.aimultiagentsys.com/"
    "https://express.aimultiagentsys.com/catalogue.json"
)

passed=0

for url in "${urls[@]}"; do
    status="$(curl -sS --max-time 30 \
        -o /dev/null -w '%{http_code}' "$url")"

    if [[ "$status" != "200" ]]; then
        echo "FAIL: HTTP $status - $url"
        false
    fi

    echo "PASS: HTTP 200 - $url"
    passed=$((passed + 1))
done

echo "=== VERIFY SUPPLIER SERVICES ==="

for supplier in solutions value express; do
    systemctl is-active --quiet "mas-mcp-$supplier"
    echo "PASS: mas-mcp-$supplier active"
done

PUBLISHING=0

echo ""
echo "=== PUBLICATION COMPLETE ==="
echo "Release ID: $RELEASE_ID"
echo "Backup: $BACKUP"
echo "Public endpoints: $passed/${#urls[@]}"
echo "Supplier services: 3/3 active"
echo "PUBLIC RELEASE PUBLICATION PASSED"
