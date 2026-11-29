# BizConnect AI

### Connecting businesses through the Agentic Web

BizConnect AI is an interconnected, multi-agent B2B
procurement demonstration built for the Cognizant
Open Agentic Web Challenge.

It demonstrates how independently hosted websites can
collaborate through AI agents, retrieve structured business
information, evaluate competing supplier quotations and
enable human-controlled purchasing decisions.

## 1. The problem

Business procurement often requires buyers to visit multiple
supplier websites, collect product information, request
quotations, compare commercial terms and manually coordinate
purchasing decisions.

Traditional websites are primarily designed for human
navigation rather than autonomous business collaboration.

BizConnect AI explores how the Agentic Web can transform
these disconnected interactions into an interconnected,
AI-assisted business workflow.

## 2. The solution

BizConnect AI connects a Buyer Coordinator with a remote
Supplier Discovery network and three independently hosted
demonstration supplier websites.

The buyer describes a procurement requirement in natural
language. Cooperating agents retrieve supplier information,
obtain structured quotations and compare available options.

The buyer retains control over the final purchasing decision
through native runtime-controlled human confirmation.

All suppliers, products, prices and transactions in this
demonstration are fictional.

## 3. Live demonstration

| Website | Purpose |
|---|---|
| [Buyer Coordinator](https://bizconnect.aimultiagentsys.com/buyer_coordinator) | Procurement interaction |
| [Supplier Discovery](https://discovery.aimultiagentsys.com/supplier_discovery) | Supplier evaluation and quotation network |
| [Demo Packaging Solutions](https://solutions.aimultiagentsys.com/) | Supplier catalogue and MCP tools |
| [Demo Value Packaging](https://value.aimultiagentsys.com/) | Supplier catalogue and MCP tools |
| [Demo Express Packaging](https://express.aimultiagentsys.com/) | Supplier catalogue and MCP tools |

### Public agent metadata

- [Buyer manifest](https://bizconnect.aimultiagentsys.com/agent-manifest.json)
- [Buyer network](https://bizconnect.aimultiagentsys.com/buyer_coordinator.network.json)
- [Buyer network links](https://bizconnect.aimultiagentsys.com/links.json)
- [Discovery manifest](https://discovery.aimultiagentsys.com/agent-manifest.json)
- [Discovery network](https://discovery.aimultiagentsys.com/supplier_discovery.network.json)
- [Discovery action catalogue](https://discovery.aimultiagentsys.com/discovered-actions.json)
- [Supplier OpenAPI specification](https://solutions.aimultiagentsys.com/openapi.json)

## 4. Architecture

```mermaid
flowchart TD
    U[Buyer] --> B[Buyer Coordinator]
    U --> K[User-owned LLM credentials]
    K --> R[Browser Agentic Web Runtime]
    B --- R
    R -->|Approved cross-site delegation| D[Supplier Discovery]
    D --> Q[Supplier Quotation Agent]
    Q -->|MCP| S1[Demo Packaging Solutions]
    Q -->|MCP| S2[Demo Value Packaging]
    Q -->|MCP| S3[Demo Express Packaging]
    S1 --> C1[Supplier catalogue and quotation engine]
    S2 --> C2[Supplier catalogue and quotation engine]
    S3 --> C3[Supplier catalogue and quotation engine]
    B --> A[Native human confirmation]
    A --> P[Simulated purchase receipt]
```

### Agent responsibilities

| Agent | Responsibility |
|---|---|
| Buyer Coordinator | Understand buyer requirements, delegate supplier evaluation, compare results and present purchasing options |
| Supplier Discovery | Coordinate supplier discovery and evaluation |
| Supplier Quotation Agent | Retrieve supplier catalogues and structured quotations through MCP |

The three supplier websites expose business capabilities
through MCP. They are not three additional agent networks.

Agent reasoning executes in the browser using the Agentic
Web runtime. Supplier-side Python services provide
deterministic catalogue and quotation operations.

## 5. Key capabilities

- Natural-language procurement requirement extraction.
- Cross-origin agent network collaboration.
- Internal multi-agent coordination.
- Grounded supplier catalogue retrieval through MCP.
- Competitive price, stock, MOQ and delivery evaluation.
- Supplier-owned deterministic quotation calculation.
- Structured, non-binding demonstration quotations.
- Explicit reporting of missing commercial information.
- Supplier discovery failure isolation.
- OpenAPI-based discovered read action.
- Runtime-controlled human purchase confirmation.
- Simulated purchase receipt generation.
- Page-scoped duplicate purchase prevention.
- Observable agent and tool execution traces.
- Bring Your Own Key (BYOK) model configuration.

## 6. Try the demonstration

### Configure your model

1. Open the Buyer Coordinator website.
2. Open the runtime model settings.
3. Select a supported LLM provider and model.
4. Enter your own valid API credentials.
5. Save the configuration.

A valid provider account, supported model and available API
quota are required. Provider charges may apply.

The public application does not include a shared LLM API key.

### Submit a procurement request

Enter the following prompt:

> I need 5000 corrugated packaging boxes delivered to
> Chennai within 10 days. My maximum product price is
> INR 25 per box, excluding GST and delivery charges.
> Compare available suppliers and obtain fresh quotations.
> Do not place any order.

Approve the cross-site agent connection if prompted.

The agents retrieve supplier catalogues and request
quotations through the connected MCP services.

### Illustrative comparison

The following example shows three comparable 3-ply
corrugated box offers from the demonstration catalogues.

| Supplier | Unit price | Product subtotal | Lead time |
|---|---:|---:|---:|
| Demo Value Packaging | INR 16 | INR 80,000 | 9 days |
| Demo Packaging Solutions | INR 18 | INR 90,000 | 5 days |
| Demo Express Packaging | INR 21 | INR 105,000 | 2 days |

For 5000 boxes, the illustrative comparison demonstrates
a product subtotal difference of INR 25,000 and a
delivery lead-time difference of 7 days between the
lowest-cost and fastest offers.

GST and delivery charges are excluded. The final landed
cost is unknown. Other eligible product variants may
also appear in the agent response.

These are demonstration catalogue values, not live
commercial market prices.

### Human-supervised purchase

Select a fresh quotation returned by the agents.

Confirm the product specifications, quantity and commercial
terms, then request a simulated purchase.

Review the proposed action and its arguments.

Use the native confirmation controls to approve or cancel.

A successful approval produces a simulated purchase
receipt. Cancellation does not complete the purchase.

No real order, payment or stock reservation is created.

## 7. Agentic Web interoperability

BizConnect AI demonstrates the following Agentic Web
capabilities:

- Publicly accessible agent network JSON.
- Independently hosted HTTPS agent origins.
- URL-based cross-website network references.
- Browser-side agent execution.
- User-controlled LLM configuration.
- Internal and remote agent collaboration.
- Grounded external MCP tools.
- OpenAPI-based action discovery.
- Native CRUSE action review and confirmation.
- Closed peer policies with declared allowed origins.
- Observable execution traces.

These capabilities have been demonstrated within the
implemented hackathon scenario.

This is not a certification of complete interoperability
or compliance with every evolving specification requirement.

## 8. Technology stack

| Layer | Technology |
|---|---|
| Agent definitions | Neuro-SAN and HOCON |
| Browser execution | Agentic Web browser runtime |
| Agent website generation | nsdeploy |
| External business tools | Model Context Protocol |
| Discovered HTTP action | OpenAPI and CRUSE |
| Supplier services | Python, FastMCP, Uvicorn |
| Supplier data | JSON catalogues |
| Quotation calculation | Python |
| Purchase simulation | JavaScript |
| Public web hosting | Nginx on Ubuntu |
| HTTPS | Let's Encrypt and Certbot |
| Service management | systemd |
| Deployment automation | PowerShell, Bash, SSH, rsync |
| Version control | Git |

## 9. Repository structure

```text
bizconnectai/
  agents/
    buyer_coordinator.hocon
    supplier_discovery.hocon
    manifest.hocon
    sites/
  suppliers/
    demo_packaging/
    demo_packaging_2/
    demo_packaging_3/
    quotation_engine.py
    requirements.txt
  scripts/
    prepare-runtime.ps1
    serve-static.py
    build-public-release.ps1
    deploy-public-release.ps1
    deploy-public-release.sh
    verify-public-release.ps1
  tests/
    test_quotation_engine.py
    test_purchase_actions.mjs
  deployment/
    vps/
  docs/
  requirements-build.txt
  README.md
```

## 10. Developer setup

The development environment was verified using Windows,
PowerShell, Python 3.12.5 and Node.js 24.9.0.

Create and activate a Python virtual environment:

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
```

Install the pinned direct dependencies:

```powershell
python -m pip install -r requirements-build.txt
python -m pip install -r suppliers/requirements.txt
python -m pip check
```

The official Agentic Web repository must be available at
the location expected by scripts/prepare-runtime.ps1.

Pinned upstream Agentic Web revision:

    f154be8f43fb6152be221279cada7da6a1e931ea

Pinned nsdeploy revision:

    486ecf26aa8775963f9b765f894734bef1ac9817

Prepare the reproducible browser runtime:

```powershell
.\scripts\prepare-runtime.ps1
```

### Local supplier services

Run each supplier website and MCP service in a separate
terminal from the project root.

| Command | Port |
|---|---:|
| python suppliers/demo_packaging/server.py | 8092 |
| python suppliers/demo_packaging/mcp_server.py | 8093 |
| python suppliers/demo_packaging_2/server.py | 8094 |
| python suppliers/demo_packaging_2/mcp_server.py | 8095 |
| python suppliers/demo_packaging_3/server.py | 8096 |
| python suppliers/demo_packaging_3/mcp_server.py | 8097 |

Activate the Python virtual environment in each terminal.

### Public release build

```powershell
.\scripts\build-public-release.ps1
```

The public release build uses the deployed supplier OpenAPI
endpoint and generates static agent website bundles.

It requires network access and a new release output directory.

The build does not require a shared LLM API key.

### Deployment

See [VPS Deployment and Recovery](deployment/vps/README.md)
for the captured server configuration, release transfer,
publication, verification and recovery procedures.

Deployment scripts target the project infrastructure and
require authorized server access. They are not generic
third-party hosting installers.

## 11. Testing and verification

Run the application regression tests:

```powershell
python -m unittest discover -s tests -p "test_quotation_engine.py" -v

node --test tests/test_purchase_actions.mjs
```

Verify the public deployment:

```powershell
.\scripts\verify-public-release.ps1
```

### Engineering release evidence

| Verification | Passed |
|---|---:|
| Python quotation engine tests | 17 |
| JavaScript purchase action tests | 24 |
| Deployed runtime peer policy checks | 12 |
| Deployed runtime budget and router checks | 10 |
| Public endpoint and configuration checks | 21 |
| Total across verification milestones | 84 |

The 22 runtime checks were performed separately against
deployed runtime functions. They are not included in the
two application regression commands above.

Public browser acceptance testing also demonstrated:

- Buyer-to-Discovery cross-site execution.
- Internal Supplier Quotation Agent execution.
- Successful MCP calls to all three suppliers.
- Fresh supplier quotation comparison.
- Rejection of chat-only purchase authorization.
- Native human cancellation and approval.
- Simulation-only purchase receipt.
- Duplicate quotation execution refusal.
- Supplier outage and subsequent recovery.
- Discovered OpenAPI read action execution.
- Independent browser credential configuration.

Engineering release baseline:

    8b095269d236869bd953a94dcbb6f13c9815f6cb

## 12. Security and human control

The implementation uses:

- User-owned LLM credentials.
- HTTPS public websites.
- Declared closed peer policies.
- Restricted supplier browser CORS configuration.
- Destination-specific action bridge framing rules.
- Sandbox worker content security policy.
- Dedicated non-login supplier service account.
- Runtime-controlled irreversible action confirmation.
- Quotation structure, expiry and arithmetic validation.
- Simulation-only purchase receipts.

CORS restrictions are browser controls, not supplier
authentication or authorization.

Browser credential storage is not a hardened secret vault.

No real financial transactions are supported.

## 13. Known limitations

BizConnect AI is a hackathon demonstration, not a
commercial procurement platform.

- Supplier discovery is limited to three connected
  fictional suppliers.
- Quotations are unsigned and their authenticity is
  not independently verified.
- Quotations are non-binding and valid for 24 hours.
- Duplicate protection is limited to the loaded page.
- No persistent transaction ledger is implemented.
- GST, freight and final landed costs are not calculated.
- Full product specifications are not included in receipts.
- No real purchases, payments or inventory reservations.
- Ordinary reversible write confirmation limitations in
  the upstream runtime remain documented.
- Some adversarial runtime and private-context scenarios
  have not been independently exercised end to end.
- Default model and router acceptance is not fully verified.
- Automatic deployment rollback has not been deliberately
  failure-tested.
- Complete fresh-server recovery has not been exercised.
- Direct build dependencies are pinned, but the complete
  transitive build dependency tree is not locked.

These limitations define the current demonstration
boundary and must not be interpreted as production
transaction guarantees.

## 14. Future potential

The Agentic Web approach could enable businesses to
expose machine-readable capabilities and collaborate
through independently hosted agents.

Potential future applications include broader supplier
discovery, enterprise procurement integration, logistics
coordination and verified commercial transactions.

These are future possibilities, not implemented
capabilities of the current hackathon release.

## 15. Acknowledgements

BizConnect AI builds upon the Agentic Web ecosystem,
Neuro-SAN, nsdeploy, MCP and their contributing
open-source communities.

References:

- https://worldwideagenticweb.org/
- https://github.com/cognizant-ai-labs/agentic-web
- https://github.com/cognizant-ai-lab/neuro-san
- https://github.com/cognizant-ai-lab/nsdeploy
- https://modelcontextprotocol.io/

Built for the Cognizant Open Agentic Web Challenge.

Project source licensing and third-party attribution
requirements are subject to final submission review.

## 16. Additional documentation

- [Hackathon requirements and scope](docs/HACKATHON_REQUIREMENTS_AND_SCOPE.md)
- [VPS deployment and recovery](deployment/vps/README.md)
- [Technical architecture](docs/ARCHITECTURE.md)
- [Requirements and evidence matrix](docs/REQUIREMENTS_EVIDENCE_MATRIX.md)
- [Hackathon demonstration script](docs/DEMONSTRATION_SCRIPT.md)

**Project license:** Apache License 2.0.

- [License](LICENSE)
- [Project notice](NOTICE)
- [Third-party notices](THIRD_PARTY_NOTICES.md)
