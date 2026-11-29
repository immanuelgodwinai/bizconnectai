# BizConnect AI - Technical Architecture

## 1. Architecture overview

BizConnect AI demonstrates decentralized business
collaboration through the Agentic Web.

The solution consists of two independently hosted agent
websites, three supplier websites, three cooperating AI
agents and six supplier MCP tools.

Agent reasoning executes in the user's browser.
Supplier business operations execute through independently
addressable Python MCP services.

The demonstration uses fictional suppliers and does not
execute real commercial transactions.

## 2. Logical system architecture

```mermaid
flowchart TB
    U["Business Buyer"]

    subgraph Browser["User Browser"]
        UI["Agentic Web Chat Interface"]
        RT["Browser Agentic Web Runtime"]
        BYOK["User-owned Model Configuration"]
        BC["Buyer Coordinator"]
        SD["Supplier Discovery"]
        QA["Supplier Quotation Agent"]
        AP["Native Human Approval"]
        PA["Simulated Purchase Action"]

        UI --> RT
        BYOK --> RT
        RT --> BC
        BC -->|Approved remote delegation| SD
        SD --> QA
        BC --> AP
        AP -->|Explicit confirmation| PA
    end

    U --> UI

    subgraph PublicWeb["Public Agent Websites"]
        BW["Buyer Website and Network JSON"]
        DW["Discovery Website and Network JSON"]
    end

    BW -->|Load network| RT
    DW -->|Load remote network| RT

    RT -->|User-selected model and credentials| LLM["LLM Provider"]

    subgraph Suppliers["Independent Supplier Origins"]
        S1["Demo Packaging Solutions"]
        S2["Demo Value Packaging"]
        S3["Demo Express Packaging"]

        M1["Solutions MCP"]
        M2["Value MCP"]
        M3["Express MCP"]

        C1["Catalogue 1"]
        C2["Catalogue 2"]
        C3["Catalogue 3"]

        S1 --- M1
        S2 --- M2
        S3 --- M3

        M1 --> C1
        M2 --> C2
        M3 --> C3
    end

    QA -->|HTTPS MCP| M1
    QA -->|HTTPS MCP| M2
    QA -->|HTTPS MCP| M3

    PA --> RC["Simulation-only Receipt"]
```

The agent websites publish network definitions and runtime
assets. They do not require a centralized server-side
agent reasoning service for the public demonstration.

The supplier origins are logically independent websites
hosted on shared physical infrastructure.

## 3. Architecture principles

| Principle | Implementation |
|---|---|
| Web-native interoperability | Public HTTPS and network JSON |
| Decentralized composition | URL-based remote agent references |
| User-owned AI | Browser-configured LLM credentials |
| Grounded reasoning | Supplier-owned MCP responses |
| Deterministic business calculations | Python quotation engine |
| Human control | Native irreversible action confirmation |
| Failure isolation | Continue with available supplier tools |
| Transparency | Agent execution traces and structured receipts |
| Reproducibility | Pinned runtime and deployment scripts |

## 4. Agent responsibilities

### Buyer Coordinator

Public network:

https://bizconnect.aimultiagentsys.com/buyer_coordinator

Responsibilities:

- Interpret natural-language procurement requests.
- Extract product, quantity, budget and delivery needs.
- Identify missing product specifications.
- Delegate supplier evaluation to Supplier Discovery.
- Compare returned quotations and commercial terms.
- Present available purchasing options.
- Request native approval for a simulated purchase.
- Report success only after a successful action response.

### Supplier Discovery

Public network:

https://discovery.aimultiagentsys.com/supplier_discovery

Responsibilities:

- Receive delegated procurement requirements.
- Coordinate the internal Supplier Quotation Agent.
- Consolidate supplier evaluation results.
- Identify unavailable tools and incomplete information.
- Return structured findings to the Buyer Coordinator.

### Supplier Quotation Agent

Internal specialist within Supplier Discovery.

Responsibilities:

- Retrieve supplier catalogues through MCP.
- Evaluate product eligibility.
- Request fresh supplier quotations.
- Compare MOQ, stock, price and delivery lead time.
- Preserve supplier-provided quotation references.
- Report missing or unavailable supplier information.
- Avoid inventing supplier responses.

## 5. Agent composition

```mermaid
flowchart LR
    B["Buyer Coordinator"]
    D["Supplier Discovery"]
    Q["Supplier Quotation Agent"]

    B -->|Cross-origin network reference| D
    D -->|Internal agent invocation| Q

    Q --> M1["Solutions MCP"]
    Q --> M2["Value MCP"]
    Q --> M3["Express MCP"]
```

The Buyer Coordinator and Supplier Discovery are separate
public agent networks.

Supplier Discovery contains two cooperating agents:
the coordinating agent and its quotation specialist.

The supplier websites expose MCP capabilities rather than
additional autonomous agent networks.

## 6. Supplier capability architecture

| Supplier | Public MCP endpoint |
|---|---|
| Demo Packaging Solutions | https://solutions.aimultiagentsys.com/mcp |
| Demo Value Packaging | https://value.aimultiagentsys.com/mcp |
| Demo Express Packaging | https://express.aimultiagentsys.com/mcp |

### Published MCP tools

| Supplier | Catalogue tool | Quotation tool |
|---|---|---|
| Solutions | get_product_catalogue | get_packaging_quotation |
| Value | get_value_packaging_catalogue | get_value_packaging_quotation |
| Express | get_express_packaging_catalogue | get_express_packaging_quotation |

Each supplier maintains its own demonstration catalogue.

The three supplier services reuse a deterministic
quotation calculation module.

Quotation inputs:

- Product identifier.
- Requested quantity.
- Delivery city.

Quotation validation:

- Known product identifier.
- Positive integer quantity.
- Minimum order quantity.
- Available stock.
- Supported delivery location.

Quotation outputs include supplier identity, product
information, quantity, currency, unit price, subtotal,
delivery lead time, quotation reference, issue time,
expiry and commercial exclusions.

Quotations are fictional, unsigned, non-binding and
valid for 24 hours.

No quotation reserves stock or authorizes a purchase.

## 7. End-to-end procurement sequence

```mermaid
sequenceDiagram
    actor Buyer
    participant BC as Buyer Coordinator
    participant SD as Supplier Discovery
    participant QA as Quotation Agent
    participant MCP as Supplier MCP Services
    participant UI as Native Approval UI
    participant PA as Purchase Action

    Buyer->>BC: Submit procurement requirement
    BC->>Buyer: Request peer consent when needed
    Buyer->>BC: Approve remote connection
    BC->>SD: Delegate procurement evaluation
    SD->>QA: Retrieve supplier information

    loop Connected suppliers
        QA->>MCP: Discover tools and retrieve catalogue
        MCP-->>QA: Product information
        QA->>MCP: Request eligible quotations
        MCP-->>QA: Structured quotation or refusal
    end

    QA-->>SD: Supplier evaluation
    SD-->>BC: Consolidated results
    BC-->>Buyer: Compare quotations

    Buyer->>BC: Select quotation
    BC->>UI: Propose simulated purchase

    alt Human cancels
        UI-->>Buyer: Cancelled without execution
    else Human confirms
        UI->>PA: Execute reviewed action
        PA->>PA: Validate terms and duplicate state
        PA-->>BC: Receipt or business refusal
        BC-->>Buyer: Report actual outcome
    end
```

The diagram illustrates the intended logical sequence.
Runtime scheduling and the number of supplier calls
may vary according to the request and model behavior.

## 8. Human-supervised action architecture

```mermaid
flowchart TD
    A["Quotation selected"] --> B["Propose irreversible action"]
    B --> C["Native action review"]
    C --> D{"Human confirms?"}

    D -->|No| E["No purchase execution"]
    D -->|Yes| F["Validate quotation arguments"]

    F --> G{"Valid and unused?"}
    G -->|No| H["Purchase refused"]
    G -->|Yes| I["Generate simulated receipt"]

    I --> J["Record quotation in page memory"]
    J --> K["Report simulated purchase completed"]
```

The simulate_purchase action is classified as
irreversible and local-only.

The model cannot authorize execution by supplying
an approval flag in the action arguments.

Chat-based approval is not a substitute for native
runtime confirmation.

The action validates quotation structure, expiry,
commercial terms, arithmetic and page-scoped
duplicate state.

The action does not independently authenticate
supplier-issued quotations.

Successful execution produces a simulation-only receipt.

No real order, payment or stock reservation occurs.

## 9. OpenAPI action interoperability

The Solutions supplier publishes an OpenAPI document:

https://solutions.aimultiagentsys.com/openapi.json

Supplier Discovery exposes a discovered read action:

    get_catalogue_json_6b83eca1

The action retrieves:

https://solutions.aimultiagentsys.com/catalogue.json

This demonstrates OpenAPI-based action discovery and
browser execution in addition to autonomous MCP retrieval.

The discovered action is a read capability and is not
the primary supplier quotation orchestration mechanism.

## 10. Trust boundaries and security controls

```mermaid
flowchart LR
    subgraph UserBoundary["User Browser"]
        K["User API Credentials"]
        R["Browser Runtime"]
        A["Human Approval"]
        K --> R
    end

    subgraph AgentOrigins["Public Agent Origins"]
        B["Buyer Origin"]
        D["Discovery Origin"]
    end

    subgraph SupplierOrigins["Supplier Origins"]
        S["Public Supplier MCP Services"]
    end

    R -->|User-owned credentials| L["Selected LLM Provider"]
    B -->|Declared peer relationship| D
    D -->|Allowed supplier origins| S
    R -->|Approved remote execution| D
    A --> P["Local Simulation Action"]
```

### Credential boundary

The browser runtime uses the user's selected LLM
configuration.

The public agent website does not require a shared
server-side LLM API key.

Remote agent composition uses the caller-controlled
router configuration.

Independent browser credential configuration and
router selection checks have been demonstrated.

Complete private-context isolation across every
adversarial scenario has not been independently verified.

### Peer policies

Buyer Coordinator declares the following allowed origins:

- https://bizconnect.aimultiagentsys.com
- https://discovery.aimultiagentsys.com

Supplier Discovery declares the following allowed origins:

- https://discovery.aimultiagentsys.com
- https://solutions.aimultiagentsys.com
- https://value.aimultiagentsys.com
- https://express.aimultiagentsys.com

Both public manifests use closed peer policies.

These are runtime policy controls, not immutable
network-level firewalls.

### Browser security

- Public metadata supports cross-origin discovery.
- Supplier catalogue and MCP CORS is restricted.
- Action bridge framing is origin-restricted.
- Sandbox workers have restrictive content security policy.
- HTTPS protects data in transit.

CORS is not an authentication or authorization mechanism.

### Supplier execution security

Supplier MCP services run under a dedicated non-login
service account with systemd hardening.

The Python services bind to loopback interfaces.
Nginx provides the public HTTPS endpoints.

## 11. Failure handling

| Failure scenario | Implemented behavior |
|---|---|
| Unknown product | Supplier quotation refusal |
| Invalid quantity | Supplier quotation refusal |
| Insufficient stock | Supplier quotation refusal |
| Unsupported city | Supplier quotation refusal |
| Unavailable supplier discovery transport | Continue with available suppliers |
| Missing commercial terms | Report unknown information |
| Expired quotation | Simulated purchase refusal |
| Incorrect subtotal | Simulated purchase refusal |
| Duplicate quotation | Refusal within loaded page |
| Human cancellation | No simulated purchase execution |

The browser runtime contains reproducible corrections
for supplier discovery transport failure isolation.

These corrections do not claim comprehensive recovery
from every MCP timeout or post-discovery failure.

## 12. Physical deployment architecture

```mermaid
flowchart TB
    Internet["Public Internet and User Browsers"]
    LLM["External LLM Provider"]

    Internet -->|HTTPS| N["Nginx on Ubuntu VPS"]
    Internet -->|Direct BYOK requests| LLM

    subgraph VPS["Shared VPS Infrastructure"]
        N --> Main["Main Website"]
        N --> B["Buyer Static Bundle"]
        N --> D["Discovery Static Bundle"]

        N --> S1["Solutions Website"]
        N --> S2["Value Website"]
        N --> S3["Express Website"]

        N -->|Loopback 8093| M1["Solutions MCP Service"]
        N -->|Loopback 8095| M2["Value MCP Service"]
        N -->|Loopback 8097| M3["Express MCP Service"]

        M1 --> C1["Solutions Catalogue"]
        M2 --> C2["Value Catalogue"]
        M3 --> C3["Express Catalogue"]
    end
```

Hosting environment:

- Ubuntu 24.04 LTS.
- Nginx HTTPS reverse proxy and static hosting.
- Python 3.12 supplier services.
- systemd service supervision.
- Let's Encrypt certificates managed by Certbot.
- SSH-based authorized deployment.
- Firewall and dedicated service accounts.

The public demonstration does not require a server-side
LLM inference service, database or transaction ledger.

## 13. Release architecture

```mermaid
flowchart LR
    A["Git Source"] --> B["Pinned Upstream Runtime"]
    B --> C["Reproducible Runtime Preparation"]
    C --> D["Static Release Build"]
    D --> E["Validation and SHA256 Archive"]
    E --> F["Authorized SSH Transfer"]
    F --> G["VPS Staging"]
    G --> H["Backup Existing Websites"]
    H --> I["Publish Static Bundles"]
    I --> J["Public Verification"]
```

Release scripts:

- scripts/prepare-runtime.ps1
- scripts/build-public-release.ps1
- scripts/deploy-public-release.ps1
- scripts/deploy-public-release.sh
- scripts/verify-public-release.ps1

The publication script includes backup and attempted
rollback on publication failure.

Publication is not atomic and automatic rollback has
not been deliberately failure-tested.

See deployment/vps/README.md for deployment details.

## 14. Engineering baseline

BizConnect AI engineering commit:

    8b095269d236869bd953a94dcbb6f13c9815f6cb

Official Agentic Web runtime revision:

    f154be8f43fb6152be221279cada7da6a1e931ea

nsdeploy revision:

    486ecf26aa8775963f9b765f894734bef1ac9817

Verification results:

- 17 quotation engine tests passed.
- 24 purchase action tests passed.
- 12 deployed runtime peer policy checks passed.
- 10 deployed runtime budget and router checks passed.
- 21 public endpoint and configuration checks passed.

Total: 84 automated checks across verification milestones.

The 22 runtime checks were executed separately and are
not currently included in the tracked regression suite.

Public browser acceptance tests additionally demonstrated
cross-site delegation, internal agent execution, supplier
MCP calls, native approval, cancellation, simulated receipt
generation and supplier outage recovery.

## 15. Architecture limitations

- Discovery is limited to three connected fictional suppliers.
- All commercial data is demonstration data.
- Supplier quotation authenticity is not independently verified.
- Duplicate protection is page-scoped and non-persistent.
- No commercial transaction ledger is implemented.
- GST, freight and landed totals are not calculated.
- Supplier websites share physical hosting infrastructure.
- Browser credential storage is not a hardened secret vault.
- Some private-context and adversarial runtime scenarios
  remain incompletely verified.
- Ordinary reversible write confirmation limitations
  remain documented in the upstream runtime.
- Complete official specification compliance is not claimed.
- Full fresh-server recovery has not been exercised.

These are explicit hackathon demonstration boundaries.

No additional business functionality is introduced by
this architecture documentation.
