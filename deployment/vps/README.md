# BizConnect AI - VPS Deployment and Recovery

## Purpose

This directory preserves the working hackathon demonstration
server configuration. It is a recovery reference, not an
unattended fresh-server provisioning system.

## Environment

- Ubuntu 24.04 LTS
- Nginx 1.24.0
- Python 3.12.3
- Git 2.43.0
- rsync 3.2.7
- Certbot 2.9.0
- Administrative account: masadmin
- Supplier service account: masmcp

See environment.txt and supplier-dependencies.txt for the
captured environment baseline.

## Public websites

| Website | Purpose |
|---|---|
| aimultiagentsys.com | Main website |
| bizconnect.aimultiagentsys.com | Buyer Coordinator |
| discovery.aimultiagentsys.com | Supplier Discovery |
| solutions.aimultiagentsys.com | Demo supplier |
| value.aimultiagentsys.com | Demo supplier |
| express.aimultiagentsys.com | Demo supplier |

All supplier data and purchase simulations are fictional.

## Server directory structure

- /var/www/aimultiagentsys/main
- /var/www/aimultiagentsys/bizconnect
- /var/www/aimultiagentsys/discovery
- /var/www/aimultiagentsys/solutions
- /var/www/aimultiagentsys/value
- /var/www/aimultiagentsys/express
- /opt/aimultiagentsys/bizconnectai
- /var/backups

## Supplier MCP services

| Service | Loopback port | Source directory |
|---|---|---|
| mas-mcp-solutions | 8093 | suppliers/demo_packaging |
| mas-mcp-value | 8095 | suppliers/demo_packaging_2 |
| mas-mcp-express | 8097 | suppliers/demo_packaging_3 |

The services bind to loopback interfaces. Nginx exposes
their MCP endpoints over public HTTPS.

Supplier services run under a dedicated non-login account.

## Initial server recovery sequence

1. Install the required operating system packages.
2. Create administrative and supplier service accounts.
3. Configure SSH key authentication and firewall rules.
4. Restore DNS records for the public websites.
5. Create application and website directories.
6. Restore approved supplier source files and catalogues.
7. Create the supplier Python virtual environment.
8. Install dependencies from suppliers/requirements.txt.
9. Publish the supplier static website files.
10. Set the Solutions OpenAPI server URL to its public
    HTTPS origin and save the JSON without a UTF-8 BOM.
11. Install and enable the supplier systemd services.
12. Configure initial HTTP Nginx virtual hosts.
13. Obtain fresh HTTPS certificates through Certbot.
14. Review and apply the captured Nginx configuration.
15. Validate Nginx and reload the service.
16. Build and publish both agent website bundles.
17. Execute public verification and browser acceptance tests.

Do not install the captured HTTPS configuration before
its referenced certificate files exist.

Do not overwrite system-wide MIME configuration blindly.
Ensure application/javascript includes both js and mjs.

## HTTPS certificates

Certificates are managed by Certbot.

The captured configuration contains certificate paths only.
Certificates and private keys are not stored in Git.

Issue or restore certificates securely on the target server.

## Build and deployment

From the project root on the Windows development computer,
activate the project virtual environment.

Install the pinned direct build dependencies if required:

    python -m pip install -r requirements-build.txt

Prepare the official Agentic Web repository at the commit
specified in scripts/prepare-runtime.ps1.

Build the release:

    .\scripts\build-public-release.ps1

The build requires a new output directory and access to
the public supplier OpenAPI endpoint.

Transfer the release:

    .\scripts\deploy-public-release.ps1

Record the release ID returned by the transfer script.

Transfer scripts/deploy-public-release.sh to the VPS
release management directory if it is not already present.

On the VPS, as masadmin:

    cd ~/bizconnect-public-release
    bash deploy-public-release.sh RELEASE_ID

Replace RELEASE_ID with the actual uploaded release ID.

Back on the development computer:

    .\scripts\verify-public-release.ps1

## Rollback

The publication script backs up both existing agent
websites before replacing their contents.

If publication or endpoint verification fails, it attempts
to restore the previous website files automatically.

Backup directories are reported in the publication output.

Automatic rollback has not been deliberately failure-tested.

## Verification baseline

- Automated functional and runtime checks: 63 passed
- Public endpoint and policy verification: 21 passed
- Three public supplier MCP services verified
- Public multi-agent procurement verified
- Human-confirmed simulated purchase verified
- Cancellation and duplicate purchase refusal verified
- Supplier outage and recovery verified
- Public cross-site execution trace verified

## Known deployment limitations

- Publication is not an atomic zero-downtime operation.
- A complete fresh-server recovery has not been exercised.
- Direct build dependencies are pinned; the complete
  transitive build dependency tree is not locked.
- Credential pattern scans are precautionary checks,
  not comprehensive security audits.
- The website publication script does not provision
  supplier services, DNS, certificates or Nginx.
- Public endpoint checks do not replace browser-level
  LLM, MCP and human approval acceptance testing.

## Credential handling

Never commit API keys, SSH private keys, TLS private keys,
.env files or personal credentials.

The browser uses the user's own LLM API credentials.

No shared production LLM API key is required by the
static website deployment.
