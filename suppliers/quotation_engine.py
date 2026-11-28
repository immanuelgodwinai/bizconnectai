import json
from datetime import datetime, timedelta, timezone
from decimal import Decimal
from pathlib import Path
from uuid import uuid4


def generate_quotation(
    catalogue_path: Path,
    product_id: str,
    quantity: int,
    delivery_city: str,
) -> dict:

    def refuse(reason):
        return {
            "ok": False,
            "status": "quotation_refused",
            "reason": reason,
            "is_demo": True,
        }

    if type(quantity) is not int or quantity <= 0:
        return refuse("Quantity must be a positive integer.")

    with catalogue_path.open("r", encoding="utf-8-sig") as file:
        catalogue = json.load(file)

    supplier = catalogue["supplier"]
    terms = catalogue["commercial_terms"]

    product = next(
        (
            item for item in catalogue["products"]
            if item["id"] == product_id
        ),
        None,
    )

    if product is None:
        return refuse("Product ID not found.")

    if quantity < product["minimum_order_quantity"]:
        return refuse("Quantity is below minimum order quantity.")

    if quantity > product["available_stock"]:
        return refuse("Requested quantity exceeds available stock.")

    allowed_cities = [
        city.casefold() for city in terms["delivery_regions"]
    ]

    if delivery_city.strip().casefold() not in allowed_cities:
        return refuse("Delivery city is outside the supported region.")

    unit_price = Decimal(str(product["unit_price"]))
    subtotal = unit_price * quantity
    issued_at = datetime.now(timezone.utc)
    valid_until = issued_at + timedelta(hours=24)

    return {
        "ok": True,
        "status": "quotation_generated",
        "quotation_id": f"DEMO-Q-{uuid4().hex.upper()}",
        "is_demo": True,
        "binding": False,
        "supplier_id": supplier["id"],
        "supplier_name": supplier["name"],
        "product_id": product["id"],
        "product_name": product["name"],
        "specifications": product["specifications"],
        "quantity": quantity,
        "currency": catalogue["currency"],
        "unit_price": str(unit_price.quantize(Decimal("0.01"))),
        "product_subtotal": str(subtotal.quantize(Decimal("0.01"))),
        "gst_included": terms["gst_included"],
        "delivery_charges_included": terms["delivery_charges_included"],
        "landed_total": None,
        "delivery_city": delivery_city.strip(),
        "delivery_lead_time_days": product["delivery_lead_time_days"],
        "issued_at": issued_at.isoformat(),
        "valid_until": valid_until.isoformat(),
        "stock_reserved": False,
        "purchase_authorized": False,
        "purchase_requires_approval": True,
        "disclaimer": (
            "Fictional, non-binding demonstration quotation. "
            "GST and delivery charges are excluded. "
            "No stock reservation or order has been created."
        ),
    }
