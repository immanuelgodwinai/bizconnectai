
import json
from pathlib import Path
import sys

import uvicorn
from mcp.server.fastmcp import FastMCP
from mcp.server.transport_security import TransportSecuritySettings
from starlette.middleware.cors import CORSMiddleware


sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from quotation_engine import generate_quotation

CATALOGUE_PATH = Path(__file__).resolve().parent / "catalogue.json"

ALLOWED_ORIGINS = [
    "http://127.0.0.1:8090",
    "http://127.0.0.1:8091",
    "http://127.0.0.1:8100",
    "http://127.0.0.1:8101",
    "https://bizconnect.aimultiagentsys.com",
    "https://discovery.aimultiagentsys.com",
]


mcp = FastMCP(
    name="Demo Express Packaging",
    instructions=(
        "Provides read-only access to the demonstration "
        "supplier product catalogue."
    ),
    host="127.0.0.1",
    port=8097,
    streamable_http_path="/mcp",
    json_response=True,
    stateless_http=True,
    transport_security=TransportSecuritySettings(
        enable_dns_rebinding_protection=True,
        allowed_hosts=[
            "127.0.0.1:8097",
            "localhost:8097",
            "express.aimultiagentsys.com",
            "express.aimultiagentsys.com:443",
        ],
        allowed_origins=ALLOWED_ORIGINS,
    ),
)


@mcp.tool()
def get_express_packaging_catalogue() -> str:
    """
    Retrieve the Demo Express Packaging demonstration catalogue,
    including products, prices, stock, minimum order quantities,
    lead times and commercial terms.

    This is a read-only operation. It does not create quotations,
    place orders or make commercial commitments.
    """
    with CATALOGUE_PATH.open("r", encoding="utf-8-sig") as file:
        catalogue = json.load(file)

    return json.dumps(catalogue, ensure_ascii=False)



@mcp.tool()
def get_express_packaging_quotation(
    product_id: str,
    quantity: int,
    delivery_city: str,
) -> str:
    """
    Generate a non-binding demonstration quotation from Demo Express Packaging.

    Use a product ID retrieved from this supplier's catalogue.
    Validates quantity, stock, MOQ and delivery region.
    Returns pricing, specifications, validity and delivery terms.
    Does not reserve stock, place orders or authorize purchases.
    """
    quotation = generate_quotation(
        CATALOGUE_PATH,
        product_id,
        quantity,
        delivery_city,
    )

    return json.dumps(quotation, ensure_ascii=False)

app = CORSMiddleware(
    app=mcp.streamable_http_app(),
    allow_origins=ALLOWED_ORIGINS,
    allow_methods=["GET", "POST", "DELETE", "OPTIONS"],
    allow_headers=[
        "Content-Type",
        "Accept",
        "MCP-Protocol-Version",
        "Mcp-Session-Id",
    ],
    expose_headers=["Mcp-Session-Id"],
    allow_credentials=False,
)


if __name__ == "__main__":
    uvicorn.run(
        app,
        host="127.0.0.1",
        port=8097,
    )
