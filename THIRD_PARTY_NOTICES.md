# Third-Party Notices

## 1. Project license

BizConnect AI is distributed under the Apache License,
Version 2.0, subject to the rights of the respective
copyright holders.

See LICENSE for the complete license text.

## 2. Worldwide Agentic Web

Repository:
https://github.com/cognizant-ai-labs/agentic-web

Pinned revision:
f154be8f43fb6152be221279cada7da6a1e931ea

Upstream license: Apache License 2.0.

Used for the portable agent network specification,
browser runtime reference and interoperability model.

## 3. Neuro-SAN

Repository:
https://github.com/cognizant-ai-lab/neuro-san

Development version: 0.7.27.

Used for multi-agent network representation,
development and agent orchestration.

## 4. nsDeploy

Repository:
https://github.com/cognizant-ai-lab/nsdeploy

Pinned revision:
486ecf26aa8775963f9b765f894734bef1ac9817

Used for agent network publication, browser execution,
cross-site composition, BYOK, MCP and site actions.

## 5. Runtime modifications

BizConnect AI includes a reproducible runtime
preparation script:

scripts/prepare-runtime.ps1

The script modifies the reference runtime's runner.js
and mcp.js to improve recovery from selected MCP
transport-unavailability conditions.

These modifications are specific to BizConnect AI
and are not represented as upstream functionality.

Existing upstream notices must be preserved.

## 6. Additional dependencies

The project uses additional third-party software,
including:

- Model Context Protocol Python SDK
- Uvicorn
- Starlette
- Python
- Node.js
- Nginx

Dependency versions are recorded in the applicable
requirements and deployment documentation.

Each dependency remains subject to its own license.

## 7. External services

The demonstration supports user-selected LLM
inference through the browser runtime.

External inference services remain subject to their
respective service terms and pricing.

No provider credential is distributed with this project.

## 8. Distribution obligations

This document is an attribution summary, not an
exhaustive dependency license inventory.

When redistributing generated runtime bundles,
preserve applicable upstream licenses, copyright
notices and required attribution files.

Third-party components are not relicensed by the
BizConnect AI project license.

## 9. Demonstration data

Supplier identities, catalogues, quotations and
purchase receipts are fictional demonstration data.

No commercial affiliation or endorsement is implied.
