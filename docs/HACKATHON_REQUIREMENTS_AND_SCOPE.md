# BizConnect AI — Hackathon Requirements and Scope

> **Current release status - 30 November 2026**
>
> Public engineering release completed at commit 8b09526.
> This document preserves historical development evidence.
> For current verification and outstanding compliance gaps,
> see [Requirements and Evidence Matrix](REQUIREMENTS_EVIDENCE_MATRIX.md).


**Baseline:** 28 November 2026 | **Status:** Local demo verified; public release pending | **Scope:** Frozen business functionality

## 1. Objective
Build and publicly host an interconnected Open Agentic Web application demonstrating evidence-based B2B procurement: understand buyer requirements, retrieve supplier data, compare offers, obtain non-binding demonstration quotations, and simulate a purchase only after runtime-controlled human confirmation. All suppliers and commercial data are fictional. No real orders or payments.

## 2. Source of requirements
- Official repository README, reviewed from local clone `\agentic-web`, 28 November 2026: https://github.com/cognizant-ai-labs/agentic-web
- `docs/worldwide_agentic_web_mvp_spec.md`, especially section 6 and user-owned writes; reviewed excerpts only.
- `skills/agentify-website/references/site_actions.md`, reviewed local copy.
- Official submission portal: https://cognizant-agenticweb.devpost.com/ — latest rules and deliverables still to be verified.
- Record the exact upstream commit and specification version before release. The repository is evolving. Do not treat this matrix as a certification of full compliance.

## 3. Requirements-to-solution traceability

Status: **Local pass** = demonstrated locally; **Partial** = some evidence exists; **Open** = not yet verified or implemented. Public acceptance is separate from local acceptance.

| ID | Source / requirement | BizConnect AI solution | Status | Acceptance evidence / remaining work |
|---|---|---|---|---|
| H01 | README: public agentic website | Buyer and Supplier Discovery sites | Open | Both accessible on distinct public HTTPS origins |
| H02 | README: public data-only network JSON | nsdeploy generated network and manifest | Partial | Fetch public JSON; no unresolved includes, local paths or secrets |
| H03 | README: browser execution | Official browser runtime | Local pass | Repeat on public deployment; verify no server-side agent execution dependency |
| H04 | README: user interaction | Buyer and Supplier Discovery chat interfaces | Local pass | Public browser interaction test |
| H05 | README: user-selected LLM and credentials | BYOK settings | Local pass | Independent browser, user-owned key; no host-funded LLM calls or embedded key |
| H06 | README: cross-network URL references | Buyer delegates to Supplier Discovery | Local pass | Public named network loads and runs in caller browser after consent |
| H07 | README: grounded MCP/WebMCP capabilities | Three supplier MCP services | Local pass | Public tool discovery and calls; correct data and CORS |
| H08 | MVP section 6: two-agent network | Add internal specialist by splitting existing responsibilities | Local pass | Publish a two-agent network and demonstrate internal invocation; no new business feature |
| H09 | MVP section 6: published default router/model and user-selected path | Runtime model settings | Partial | Test documented default configuration and BYOK selection without embedding credentials |
| H10 | MVP: user-owned writes | Native irreversible action confirmation | Local pass | Exact action/origin/arguments/request ID/receipt bound to reviewed proposal; decline causes no change |
| H11 | MVP: fail closed | Runtime permissions plus business validation | Partial | Denied consent, invalid inputs, unavailable tools, unknown outcomes; no false success or unsafe retry |
| H12 | MVP: observable execution (SHOULD) | Runtime traces and MCP logs | Partial | Show router, origins, calls, consent, errors and receipts without secrets |
| H13 | MVP: private context and MCP disclosure | Runtime consent and peer policy | Partial | Verify destination-scoped permissions, disclosure, key isolation and public origin restrictions |
| H14 | Site actions guidance: reversible write confirmation gap | Avoid unnecessary writes; use irreversible confirmation for simulated commitment | Open | Document runtime limitation; verify applicable spec requirements and mitigation |
| H15 | Full MVP interoperability checklist | Release compliance review | Open | Read complete current spec, including remainder of section 6; add missing mandatory checks |
| H16 | Devpost submission rules | Submission package | Open | Verify eligibility, deadlines, required links, video format/duration, source/license and other deliverables from current official rules |

## 4. Business solution scope

| ID | In-scope capability | Acceptance criterion | Status |
|---|---|---|---|
| B01 | Buyer requirement extraction | Product, quantity, location, budget, deadline, missing specs | Local pass |
| B02 | Supplier discovery within connected suppliers | Retrieve three independent demo catalogues, nine products; disclose limited coverage | Local pass |
| B03 | Competitive evaluation | Compare price, MOQ, stock, lead time and specifications; conditional eligibility and excluded charges | Local pass; wording regression needed |
| B04 | Supplier-owned quotation calculation | Structured non-binding quote with reference, validity, product/spec, quantity, currency, unit price, subtotal, terms and exclusions | Local pass |
| B05 | Quotation comparison | Retrieve actual quote responses; compare equivalent products, identify failures and missing terms | Local pass |
| B06 | Human purchase approval | Runtime confirmation of selected quote; reject stale, duplicate or invalid proposals; no model-only approval | Local pass |
| B07 | Simulated purchase receipt | Only after approved action; clearly fictional, no payment, no actual supplier commitment | Local pass |
| B08 | End-to-end public demonstration | Buyer request through remote agent, grounded supplier tools, quote comparison, approval and receipt | Open |

### Out of scope
Dynamic discovery of unknown suppliers; separate RFQ portal; additional suppliers or industries; real purchases, payments or stock reservations; enterprise procurement/ERP; production identity or multi-tenancy; custom agent registry; optional Otari/NANDA integration unless verified mandatory. No paid hosting commitment without approval. Changes required by official rules must be recorded separately from new business features.

## 5. Architecture and current baseline

```mermaid
flowchart TD
    U[Buyer browser / BYOK] --> B[Buyer Coordinator site]
    S --> I[Supplier Quotation Agent]
    B -->|Consent / remote network| S[Supplier Discovery site]
    I --> M1[Supplier 1 MCP]
    I --> M2[Supplier 2 MCP]
    I --> M3[Supplier 3 MCP]
    M1 --> C1[Demo catalogue 1]
    M2 --> C2[Demo catalogue 2]
    M3 --> C3[Demo catalogue 3]
    B --> A[Native approval / simulated receipt]
```

| Local port | Service |
|---|---|
| 8090 | Buyer Coordinator |
| 8091 | Supplier Discovery |
| 8092 / 8093 | Demo Packaging Solutions website / MCP |
| 8094 / 8095 | Demo Value Packaging website / MCP |
| 8096 / 8097 | Demo Express Packaging website / MCP |

Baseline Git commit: `822641c` (multi-supplier evaluation). Clean tree and all eight listening ports verified. Commit not confirmed pushed. Three conventional supplier sites expose MCP capabilities; they are not three separate agent networks. Existing CRUSE catalogue action is for supplier 1 only. Current MCP integration uses nsdeploy proxies; direct browser MCP on static hosting remains untested.

## 6. Milestone task tracker

Historical master checklist baseline: 53/100 activities reported complete after design review; this is not an effort estimate. The detailed tracker below uses a separate denominator: count checked tasks / total tasks. Do not mix the two metrics. Mark tasks complete only with evidence. Update this file at each milestone checkpoint.

### Foundation through 4Q.89 — completed locally
- [x] F01 Project scaffold, environment, Git and private key configuration.
- [x] F02 Buyer and Supplier Discovery agent definitions.
- [x] F03 Official runtime, editable sites and local BYOK.
- [x] F04 Cross-site delegation and consent tested.
- [x] F05 First supplier website, catalogue and OpenAPI action.
- [x] F06 First supplier MCP retrieval and buyer delegation tested.
- [x] F07 Three supplier websites and nine unique products.
- [x] F08 Three MCP endpoints with unique tool names; verified calls.
- [x] F09 Competitive evaluation via buyer; matching MCP logs.
- [x] F10 Commit `822641c`, clean tree and eight listening ports.

### 4Q.90 — Quotation processing
- [x] Q01 Review existing MCP and agent configuration.
- [x] Q02 Confirm catalogue schema and official action contract.
- [x] Q03 Implement shared deterministic quotation calculation with validation and explicit demo validity policy.
- [x] Q04 Expose unique quotation tools on all three MCP servers.
- [x] Q05 Update both agent instructions for quote retrieval/comparison and honest source reporting.
- [x] Q06 Restart targeted services; verify tool registration and catalogue regression.
- [x] Q07 Test valid quotes, arithmetic, invalid ID, quantity, MOQ, stock and delivery region.
- [x] Q08 Test buyer-to-remote-agent quotation workflow, partial failure and missing terms.
- [x] Q09 Commit and verify clean tree.

### 4Q.91 — Human approval
- [x] A01 Inspect installed runtime and official example; verify native action registration compatibility.
- [x] A02 Implement minimal site-owned simulated commitment action marked irreversible.
- [ ] A03 Validate selected quote against trusted supplier data, expiry and exact reviewed terms; bind confirmation to action arguments.
- [x] A04 Prevent duplicate/stale commitment within demo state; no model-supplied approval flag as authorization.
- [x] A05 Show human-readable supplier, product, quantity, amount, exclusions and demo warning before confirmation.
- [ ] A06 Test decline, absent confirmation callback, invalid input and bypass attempts; no state change.
- [x] A07 Test approval and receipt; handle unknown outcome without automatic retry.
- [x] A08 Document browser-only demo trust boundary and runtime write gap; commit.

### 4Q.92 — Integration and compliance
- [ ] I01 Record official upstream revision; review complete MVP spec and current Devpost rules; update matrix.
- [x] I02 Implement internal specialist using existing responsibilities; verify internal call and remote call.
- [ ] I03 Verify default router/model and BYOK paths.
- [x] I04 Test full local workflow and supplier/quote failure recovery.
- [x] I05 Correct conditional eligibility, commercial contact wording and confirmed versus potential charges.
- [ ] I06 Verify permission denial, peer policy, private context and secret handling.
- [ ] I07 Verify reproducible setup, dependency versions and release checkpoint.

### 4Q.93 — Hosting
- [ ] HST01 Select compatible hosting for static browser sites and Python MCP services; prefer free tier.
- [x] HST02 Test static bundles; resolve any proxy dependency without moving agent reasoning server-side.
- [ ] HST03 Deploy supplier data and MCP services over HTTPS.
- [ ] HST04 Deploy Buyer and Supplier Discovery on distinct HTTPS origins.
- [ ] HST05 Replace localhost references; configure public manifests, network URLs, CORS and peer policy.
- [ ] HST06 Verify no secrets or private files in public artifacts; record deployment URLs and revision.

### 4Q.94 — Public validation
- [ ] V01 Fetch manifests/network JSON from independent browser.
- [ ] V02 Verify default configuration and user-selected BYOK without host credentials.
- [ ] V03 Verify internal agent and cross-origin named network execution after consent.
- [ ] V04 Verify three public MCP catalogues and quote tools.
- [ ] V05 Verify approved, declined and invalid simulated purchase flows.
- [ ] V06 Verify failure handling, traces, privacy and public accessibility; record evidence against H01–H16.

### 4Q.95 — Documentation and submission
- [ ] S01 README: setup, architecture, BYOK, public links, demo data and limitations.
- [ ] S02 Prepare repeatable demo scenario and evidence screenshots/traces.
- [ ] S03 Prepare video and project description according to verified official rules.
- [ ] S04 Verify required source access, licenses, links and submission checklist.
- [ ] S05 Submit before verified deadline; record confirmation and final release revision.

## 7. Release gates
- Local workflow passes; no invented quotes or actual commitments.
- Every mandatory official requirement has public evidence or an explicitly documented unresolved blocker; unresolved mandatory gaps prevent claiming compliance.
- Public HTTPS, distinct agent origins, browser execution, user-controlled credentials, internal and remote calls, grounded tools and confirmation demonstrated.
- No credentials in Git, published files or traces; no real purchases or payments.
- Submission deliverables verified against current official rules, not assumptions.

## 8. Risks and decisions

| Risk / decision | Treatment |
|---|---|
| Internal-agent gap | Compliance adjustment only; reuse existing responsibilities |
| Runtime ordinary writes lack confirmation | Avoid unnecessary writes; assess spec gap explicitly |
| Native approval runtime compatibility | Inspect and test installed version; no claim of enforcement until tested |
| Static deployment and MCP proxies | Test public direct MCP/CORS or compatible transport |
| Demo quote validity / unknown GST and freight | Define explicit fictional validity; do not invent tax/freight or claim landed price |
| Official rules may change | Pin reviewed revision; verify latest rules before submission |
| Three-hour sprint | Target, not guarantee; prioritize mandatory public compliance over polish |

## 9. Progress log

| Date | Milestone | Evidence / decision | Next |
|---|---|---|---|
| 2026-11-28 | 4Q.89 | `822641c`; clean tree; ports 8090–8097 listening; multi-supplier test passed | 4Q.90 |
| 2026-11-28 | 4Q.90 design | Catalogue schema and official site action contract reviewed; internal-agent compliance gap identified | Q03 quotation implementation |

For every update record date, task ID, status, test evidence or commit, blocker and next action. Keep scope changes explicit and approved. Do not mark a local pass as public compliance.

### Milestone 4Q.90 - Quotation processing completed

- Status: COMPLETE - local demonstration verified.
- Shared deterministic quotation engine implemented.
- Three supplier-specific MCP quotation tools implemented.
- All 17 automated quotation tests passed.
- All eight local services verified running.
- Six live MCP tools discovered across three suppliers.
- Cross-website Buyer Coordinator delegation verified.
- Browser trace recorded three MCP initializations,
  three tool discovery requests and six tool calls.
- Three unique demonstration quotations returned.
- Value Packaging: INR 80,000; 9 days.
- Packaging Solutions: INR 90,000; 5 days.
- Express Packaging: INR 105,000; 2 days.
- Potential product cost savings: INR 25,000.
- Potential delivery lead time reduction: 7 days.
- Quotations are fictional, non-binding and valid for 24 hours.
- GST and freight excluded; landed total unknown.
- No purchase execution capability enabled.
- Individual MCP tool response statuses not visible in supplied trace.
- Requirements addressed: H06, H07 and B04.
- Human purchase approval enforcement remains pending.
- Public deployment and interoperability verification remain pending.
- Presentation refinements deferred to 4Q.92.
- Scope expansion: None.
- Next milestone: 4Q.91 - Enforced human purchase approval.

### 4Q.91 - Enforced human purchase approval

Status: COMPLETE - local demonstration scope
Verification date: 2026-11-28

Implementation:
- Integrated official Agentic Web browser runtime.
- Registered local-only irreversible simulate_purchase action.
- Used native CRUSE action review and human confirmation.
- Added quotation validation and page-scoped duplicate prevention.
- Updated Buyer Coordinator purchase safety instructions.
- No real orders, payments or stock reservations.

Automated verification:
- Purchase action tests: 24 passed, 0 failed.
- Quotation regression tests: 17 passed, 0 failed.

Live browser verification:
- Fresh quotations retrieved from three connected suppliers.
- Lowest-cost quotation selected: Demo Value Packaging.
- Quantity: 5000 boxes.
- Unit price: INR 16.
- Product subtotal: INR 80000.
- Chat-based approval did not execute the purchase.
- Native confirmation dialog displayed.
- Human cancellation produced no purchase receipt.
- Explicit human confirmation produced a successful receipt.
- Repeated execution of the same quotation was refused.

Evidence:
- Quotation: DEMO-Q-FA3B37BDA0B74234BDCAB088B9C93756
- Receipt: DEMO-PO-08ad686e-7d97-47e3-9683-fe48c90a2340
- Successful business status: simulated_purchase_completed
- Duplicate business status: purchase_refused

Known limitations:
- Quotations are fictional, non-binding and unsigned.
- Quotation authenticity is not independently verified.
- Duplicate protection is limited to the loaded browser page.
- Full product specifications are not included in purchase receipts.
- Production transaction security and persistence are outside
  the current demonstration implementation.
- Public HTTPS deployment and interoperability validation remain pending.

### 4Q.92 - Local integration verification

Status: LOCAL FUNCTIONAL VERIFICATION PASSED
Public release and remaining compliance checks pending.
Verification date: 2026-11-30

Implementation:
- Supplier Discovery contains two cooperating agents.
- Internal Supplier Quotation Agent retrieves catalogues and quotes.
- Buyer delegates across independently served agent websites.
- Supplier availability is reported individually.
- Static bundles execute agent reasoning in the browser.
- Three supplier MCP services support direct browser connectivity.
- Runtime discovery failures are isolated per supplier.
- Both runtime corrections are reproducible from pinned upstream.

Pinned official Agentic Web revision:
f154be8f43fb6152be221279cada7da6a1e931ea

Verified corrected runtime SHA256:
- runner.js:
  CCE8D0D9CF6582D375A6239C2D2CC90CA4D028F669E7643269BBA8E608CACAD1
- mcp.js:
  47AB050236B8309BC9D43979E4A52A2191EA2F9AF9A8460188E0724934137004

Local static services:
- Buyer Coordinator: port 8100.
- Supplier Discovery: port 8101.
- Supplier MCP endpoints: ports 8093, 8095 and 8097.

Verification evidence:
- Python quotation tests: 17 passed.
- JavaScript purchase tests: 24 passed.
- Total automated tests: 41 passed, 0 failed.
- Static browser quotation workflow passed.
- Chat-only purchase approval rejected.
- Native confirmation and cancellation passed.
- Explicit confirmation generated simulation-only receipt.
- Static purchase receipt:
  DEMO-PO-978b5ce6-92f4-4ff0-ad8d-5780a7220a8b
- Supplier failure isolation passed through proxy and direct MCP.
- Express MCP stopped: two remaining suppliers returned quotes.
- Express MCP restored: all three returned fresh quotes.
- Runtime reproducibility and JavaScript syntax checks passed.

Security review:
- BYOK cookie mirroring restricted to loopback hosts.
- Public credential isolation requires live verification.
- Caller-controlled model and router supported by runtime.
- Per-hop peer policy checks present.
- MCP HTTP headers scoped by destination URL.
- No tracked private environment files detected.
- Known API key pattern scan returned no matches.

Remaining limitations and release gates:
- Current generated manifests use open peer policy.
- Public peer policy and CORS configuration pending.
- Public HTTPS hosting and independent browser testing pending.
- Browser credential storage is not a hardened secret vault.
- Full private-context and denied-peer tests remain pending.
- Default router/model acceptance remains partially verified.
- Invalid-network, composition-cycle and budget tests pending.
- Runtime failure correction covers discovery transport failures.
- MCP timeouts and post-discovery failures are not fully tested.
- Latest static execution trace evidence is incomplete.
- Quote authenticity is not independently verified.
- Absent confirmation callback and unknown-outcome tests pending.
- Complete official compliance and Devpost rules review pending.
- Runtime hashes cover the two modified files, not all upstream files.

Scope expansion: None.
Next milestone: 4Q.93 - Public hosting.
