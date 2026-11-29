# BizConnect AI - Requirements and Evidence Matrix

## 1. Assessment baseline

Assessment date: 30 November 2026

Specification:
Minimum Viable Specification for a Worldwide Agentic Web
MVP Profile 0.3, 18 November 2026, Cognizant AI Lab.

Official repository:
https://github.com/cognizant-ai-labs/agentic-web

Pinned upstream revision:
f154be8f43fb6152be221279cada7da6a1e931ea

BizConnect AI engineering baseline:
8b095269d236869bd953a94dcbb6f13c9815f6cb

Assessment scope:
Public hackathon demonstration, not commercial production.

Status definitions:

- VERIFIED: Supported by relevant execution evidence.
- PARTIAL: Some evidence exists; verification is incomplete.
- OPEN: Required evidence has not been established.
- OPTIONAL: Extension outside the minimum profile.

This is an engineering self-assessment, not an independent
certification of specification compliance.

## 2. Official Section 6 interoperability checks

| ID | Requirement | Status | Evidence and remaining work |
|---|---|---|---|
| MVP01 | Publish two-agent network and manifest over HTTPS | VERIFIED | Public Supplier Discovery network contains two agents; public metadata and HTTPS checks passed |
| MVP02 | Published default router/model and BYOK execution | PARTIAL | User-selected OpenAI model executed successfully; published default path not fully demonstrated |
| MVP03 | Internal agent and grounded capability | VERIFIED | Supplier Quotation Agent invocation and three public supplier MCP integrations demonstrated |
| MVP04 | Approved exact named network from second origin | VERIFIED | Buyer delegates to named Supplier Discovery network; public browser execution and traces observed |
| MVP05 | Peer cannot receive user key or replace caller router | PARTIAL | Independent browser credential isolation and router function checks passed; complete network-level disclosure evidence remains incomplete |
| MVP06 | Private context denied unless explicitly allowed | PARTIAL | Runtime filtering code inspected; destination-specific positive and negative end-to-end tests remain incomplete |
| MVP07 | Invalid network, cycle, budget and denied origin handling | PARTIAL | Budget and peer policy function checks passed; complete end-to-end rejection scenarios remain incomplete |

Summary:
3 verified, 4 partially verified.

Full MVP interoperability conformance is not claimed.

## 3. Tenet One - Common Multi Agent Representation

| ID | Specification reference | Status | Evidence |
|---|---|---|---|
| T101 | Section 2: Neuro-SAN representation | VERIFIED | HOCON agent definitions and generated JSON artifacts |
| T102 | Section 2.1: Network identity and front agent | VERIFIED | Published manifests and named network execution |
| T103 | Section 2.1: Internal agent definitions | VERIFIED | Supplier Discovery and Supplier Quotation Agent |
| T104 | Section 2.1: Invocation schemas | PARTIAL | MCP and action schemas exercised; exhaustive network schema audit not completed |
| T105 | Section 2.1: Caller model precedence | PARTIAL | Caller router selection checks passed |
| T106 | Section 2.1: Explicit private-context rules | PARTIAL | Runtime filtering inspected; end-to-end proof incomplete |
| T107 | Section 2.1: External capabilities and fail closed | PARTIAL | Supplier MCP, read action and outage recovery demonstrated |
| T108 | Section 2.2: Declarative portable artifacts | VERIFIED | Generated public JSON loaded and executed successfully |

Structured output schema declarations are recommended
by the specification. Their exhaustive verification
is outside the completed evidence set.

## 4. Tenet Two - Browser Execution and Composition

| ID | Specification reference | Status | Evidence |
|---|---|---|---|
| T201 | Section 3: Browser execution | VERIFIED | Public static runtime, browser model calls and MCP requests |
| T202 | Section 3.1: Network validation | PARTIAL | Valid networks execute; malformed network rejection tests incomplete |
| T203 | Section 3.1: Agent loop | VERIFIED | Internal delegation, remote delegation and tool results observed |
| T204 | Section 3.1: Grounded capabilities and consent | PARTIAL | Grounded MCP calls demonstrated; exhaustive consent ordering evidence incomplete |
| T205 | Section 3.1: Registered site actions | VERIFIED | Local irreversible simulated purchase action |
| T206 | Section 3.1: Write review | PARTIAL | Irreversible confirmation demonstrated; ordinary write runtime limitation documented |
| T207 | Section 3.1: Accurate outcome reporting | PARTIAL | Receipt, refusal and cancellation demonstrated; unknown-outcome tests incomplete |
| T208 | Section 3.1: Bounded execution | PARTIAL | Remote and agent budget checks passed; all limit categories not independently tested |
| T209 | Section 3.2: Named network resolution | VERIFIED | Public Buyer-to-Discovery named network execution |
| T210 | Section 3.2: Exact-name rejection | OPEN | Invalid requested network name not independently tested |
| T211 | Section 3.2: Caller-controlled peer inference | PARTIAL | Caller router function checks and public browser execution |
| T212 | Section 3.2: Private-context result filtering | PARTIAL | Runtime code inspected; end-to-end tests incomplete |
| T213 | Section 3.2: Per-hop policy | PARTIAL | Closed manifests and policy function checks passed |
| T214 | Section 3.3: Public manifest | VERIFIED | Public HTTP and JSON verification |
| T215 | Section 3.3: Resolved network definition | VERIFIED | Public HTTP, JSON and browser execution |
| T216 | Section 3.3: Peer-link metadata | VERIFIED | Published Buyer-to-Discovery link |
| T217 | Section 3.3: HTTPS publication | VERIFIED | Public HTTPS endpoints |
| T218 | Section 3.3: Caller-owned link overrides | OPEN | Override isolation not independently tested |
| T219 | Section 3.4: Cross-origin artifact access | VERIFIED | Public metadata CORS and remote network execution |
| T220 | Section 3.4: Direct MCP origin access | VERIFIED | Approved-origin CORS and public browser MCP execution |
| T221 | Section 3.4: Private credential exclusion | PARTIAL | Credential isolation observed; exhaustive request inspection incomplete |

Optional coded-tool bundles are not required by the
implemented business workflow.

Cross-origin registered action transport is an extension.
The demonstrated OpenAPI read action provides additional
interoperability evidence.

## 5. Tenet Three - Pluggable Inference

| ID | Specification reference | Status | Evidence |
|---|---|---|---|
| T301 | Section 4: Published inference configuration | PARTIAL | Public router metadata exists; default execution not fully demonstrated |
| T302 | Section 4: User-selected BYOK | VERIFIED | Public browser OpenAI configuration and execution |
| T303 | Section 4: Router-only credential disclosure | PARTIAL | Independent browser isolation and router checks; exhaustive disclosure audit incomplete |
| T304 | Section 4: Peer cannot replace router | PARTIAL | Router selection function checks passed |
| T305 | Section 4: Static BYOK | VERIFIED | Direct browser model requests demonstrated |
| T306 | Section 4: Missing-key failure | PARTIAL | Fresh browser starts without credentials; explicit failure-path evidence incomplete |
| T307 | Section 4: Stored profile deletion | OPEN | Profile deletion behavior not independently tested |
| T308 | Section 4: Browser threat boundary | PARTIAL | Origin-scoped storage and worker security controls reviewed |

Publisher-funded inference is not implemented.

A same-origin BYOK forwarding proxy is not required
for the demonstrated direct OpenAI connection.

## 6. Cross-cutting security and privacy

| ID | Specification reference | Status | Evidence |
|---|---|---|---|
| SEC01 | Section 5: Untrusted peer instructions | PARTIAL | Declarative network validation and policy controls; adversarial prompt testing incomplete |
| SEC02 | Section 5: Explicit destinations | PARTIAL | Peer consent demonstrated; redirect consent not independently tested |
| SEC03 | Section 5: Consent before contact | PARTIAL | Approved remote connection demonstrated; exhaustive MCP consent sequencing incomplete |
| SEC04 | Section 5: Private context by exception | PARTIAL | Runtime filtering inspected |
| SEC05 | Section 5: Destination-scoped private context | PARTIAL | Destination-related code reviewed; execution tests incomplete |
| SEC06 | Section 5: MCP disclosure | PARTIAL | Structured supplier arguments and credential isolation observed |
| SEC07 | Section 5: Fail closed | PARTIAL | Supplier failure isolation, invalid quotation refusal and policy checks |
| SEC08 | Section 5: User-owned writes | PARTIAL | Native irreversible confirmation, cancellation and receipt demonstrated; comprehensive binding tests incomplete |
| SEC09 | Section 5: Observable execution | PARTIAL | Agent traces, model requests, MCP logs and receipts observed; exhaustive trace coverage incomplete |

Optional peer coded-tool execution is not used by
the demonstrated procurement workflow.

## 7. Business requirements

| ID | Business capability | Status |
|---|---|---|
| B01 | Buyer requirement extraction | VERIFIED |
| B02 | Discovery within three connected suppliers | VERIFIED |
| B03 | Competitive supplier evaluation | VERIFIED |
| B04 | Deterministic supplier quotation calculation | VERIFIED |
| B05 | Fresh quotation comparison | VERIFIED |
| B06 | Native human-controlled simulated purchase | VERIFIED |
| B07 | Simulation-only receipt generation | VERIFIED |
| B08 | End-to-end public procurement demonstration | VERIFIED |

Business acceptance applies to the demonstrated scenario.

Quotation authenticity, persistent replay protection,
commercial settlement and real procurement are not
implemented.

## 8. Engineering verification evidence

| Evidence ID | Verification | Result |
|---|---|---|
| E01 | Python quotation engine tests | 17 passed |
| E02 | JavaScript purchase action tests | 24 passed |
| E03 | Deployed runtime peer policy function checks | 12 passed |
| E04 | Deployed runtime budget and router function checks | 10 passed |
| E05 | Public endpoint and configuration verification | 21 passed |
| E06 | Public cross-origin agent execution | Passed |
| E07 | Internal quotation agent execution | Passed |
| E08 | Public supplier MCP operations | Passed for all three suppliers |
| E09 | Chat-only purchase authorization | Rejected |
| E10 | Native human cancellation | No simulated purchase completed |
| E11 | Native human confirmation | Simulated receipt returned |
| E12 | Duplicate quotation execution | Refused within loaded page |
| E13 | Supplier outage and recovery | Passed for tested Express outage |
| E14 | OpenAPI discovered read action | HTTP 200 and response received |
| E15 | Independent browser credential setup | Passed |
| E16 | Runtime preparation and release build | Passed |
| E17 | Release archive transfer and publication | Passed |
| E18 | Final engineering Git checkpoint | 8b09526 |

Automated checks across verification milestones: 84.

This total combines 41 application regression tests,
22 separately executed runtime function checks and
21 public endpoint/configuration checks.

The 22 runtime checks are not currently part of the
tracked automated regression suite.

## 9. Public procurement acceptance evidence

Test requirement:

- 5000 corrugated packaging boxes.
- Delivery to Chennai.
- Maximum product unit price: INR 25.
- Maximum delivery lead time: 10 days.
- No order without human confirmation.

Comparable 3-ply quotations:

| Supplier | Unit price | Product subtotal | Lead time |
|---|---:|---:|---:|
| Demo Value Packaging | INR 16 | INR 80000 | 9 days |
| Demo Packaging Solutions | INR 18 | INR 90000 | 5 days |
| Demo Express Packaging | INR 21 | INR 105000 | 2 days |

Additional eligible product variants were returned.

GST and freight excluded.
Final landed cost unknown.

Public simulated purchase evidence:

Quotation:
DEMO-Q-ED9120CD8C2349EE890623A394FA558B

Receipt:
DEMO-PO-c93a12a4-4c52-4cb3-9146-6a96248d129b

Business status:
simulated_purchase_completed

Supplier:
Demo Value Packaging

Quantity: 5000
Product subtotal: INR 80000
Delivery lead time: 9 days

Receipt timestamp:
2026-11-29T21:44:36.303Z

Real order created: false
Payment processed: false
Stock reserved: false

The repeated quotation execution returned:
purchase_refused

These are fictional demonstration records.

## 10. Public deployment evidence

Buyer:
https://bizconnect.aimultiagentsys.com/buyer_coordinator

Discovery:
https://discovery.aimultiagentsys.com/supplier_discovery

Supplier websites:
https://solutions.aimultiagentsys.com/
https://value.aimultiagentsys.com/
https://express.aimultiagentsys.com/

Public release archive SHA256:

45af6dbc6cf68bcff40a9360257cf7e1262577e7e7b9c13a8e8187497447733c

Published release ID:
20261130-034552

The rebuilt release was verified for critical artifact
equivalence, not byte-for-byte archive identity.

## 11. Outstanding interoperability evidence

The following are verification gaps, not approved
business feature additions:

- Published default router and model execution.
- Complete credential disclosure and peer router tests.
- Destination-scoped private-context allow/deny tests.
- Invalid network and exact-name rejection tests.
- Composition cycle and depth limit tests.
- End-to-end over-budget and denied-origin errors.
- Redirect destination consent checks.
- Stored BYOK profile deletion.
- Unknown write outcome and absent callback tests.
- Ordinary write confirmation runtime limitation.

No claim is made that all these requirements have passed.

If official hackathon rules require complete MVP
conformance, unresolved mandatory gaps must be
evaluated before submission.

## 12. Extensions outside the minimum profile

Section 7 identifies extensions including commercial
transactions, private stewards, A2A hosted execution,
authenticated MCP, local inference, mobile integration
and durable background execution.

These are not additional requirements of the minimum
portable network profile.

No expansion of the agreed business functionality
is authorized by this assessment.

## 13. Submission and licensing status

Official submission portal:
https://cognizant-agenticweb.devpost.com/

Current submission rules remain to be verified.

The official Agentic Web repository contains a LICENSE
file. Its terms have not yet been inspected in this
assessment.

BizConnect AI currently has no tracked LICENSE,
NOTICE or COPYING file.

Project source publication, license selection,
third-party attribution and repository access must
be reviewed before final submission.

No public source repository has yet been configured.

## 14. Final assessment

Business demonstration: VERIFIED within agreed scope.

Public deployment: VERIFIED.

Engineering release: COMPLETE.

Full MVP interoperability conformance: PARTIAL.

Hackathon submission eligibility and deliverables:
PENDING OFFICIAL RULES REVIEW.

This document supersedes historical status statements
for current release reporting. The original requirements
and scope document remains a historical development record.
