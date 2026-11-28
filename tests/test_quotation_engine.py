import sys
import unittest
from datetime import datetime
from decimal import Decimal
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "suppliers"))

from quotation_engine import generate_quotation


class QuotationTests(unittest.TestCase):

    def quote(self, folder, product, quantity, city="Chennai"):
        return generate_quotation(
            ROOT / "suppliers" / folder / "catalogue.json",
            product,
            quantity,
            city,
        )

    def test_supplier_1_pricing(self):
        result = self.quote("demo_packaging", "BOX-001", 5000)
        self.assertTrue(result["ok"])
        self.assertEqual(
            Decimal(result["product_subtotal"]),
            Decimal("90000.00"),
        )

    def test_supplier_2_pricing(self):
        result = self.quote(
            "demo_packaging_2", "VALUE-BOX-001", 5000
        )
        self.assertTrue(result["ok"])
        self.assertEqual(
            Decimal(result["product_subtotal"]),
            Decimal("80000.00"),
        )

    def test_supplier_3_pricing(self):
        result = self.quote(
            "demo_packaging_3", "EXPRESS-BOX-001", 5000
        )
        self.assertTrue(result["ok"])
        self.assertEqual(
            Decimal(result["product_subtotal"]),
            Decimal("105000.00"),
        )

    def test_invalid_product(self):
        result = self.quote("demo_packaging", "INVALID", 5000)
        self.assertFalse(result["ok"])

    def test_zero_quantity(self):
        self.assertFalse(
            self.quote("demo_packaging", "BOX-001", 0)["ok"]
        )

    def test_negative_quantity(self):
        self.assertFalse(
            self.quote("demo_packaging", "BOX-001", -100)["ok"]
        )

    def test_fractional_quantity(self):
        self.assertFalse(
            self.quote("demo_packaging", "BOX-001", 500.5)["ok"]
        )

    def test_below_moq(self):
        self.assertFalse(
            self.quote("demo_packaging", "BOX-001", 499)["ok"]
        )

    def test_exact_moq(self):
        self.assertTrue(
            self.quote("demo_packaging", "BOX-001", 500)["ok"]
        )

    def test_insufficient_stock(self):
        self.assertFalse(
            self.quote(
                "demo_packaging_2", "VALUE-BOX-002", 5000
            )["ok"]
        )

    def test_exact_stock(self):
        self.assertTrue(
            self.quote("demo_packaging", "BOX-001", 12000)["ok"]
        )

    def test_unsupported_delivery_city(self):
        self.assertFalse(
            self.quote(
                "demo_packaging", "BOX-001", 5000, "Mumbai"
            )["ok"]
        )

    def test_delivery_city_normalization(self):
        self.assertTrue(
            self.quote(
                "demo_packaging", "BOX-001", 5000, " chennai "
            )["ok"]
        )

    def test_quotation_validity(self):
        result = self.quote("demo_packaging", "BOX-001", 5000)

        issued = datetime.fromisoformat(result["issued_at"])
        expires = datetime.fromisoformat(result["valid_until"])

        self.assertEqual(
            (expires - issued).total_seconds(),
            86400,
        )

    def test_unique_quotation_references(self):
        first = self.quote("demo_packaging", "BOX-001", 5000)
        second = self.quote("demo_packaging", "BOX-001", 5000)

        self.assertNotEqual(
            first["quotation_id"],
            second["quotation_id"],
        )

    def test_purchase_safety(self):
        result = self.quote("demo_packaging", "BOX-001", 5000)

        self.assertTrue(result["is_demo"])
        self.assertFalse(result["binding"])
        self.assertFalse(result["stock_reserved"])
        self.assertFalse(result["purchase_authorized"])
        self.assertTrue(result["purchase_requires_approval"])

    def test_commercial_terms(self):
        result = self.quote("demo_packaging", "BOX-001", 5000)

        self.assertFalse(result["gst_included"])
        self.assertFalse(result["delivery_charges_included"])
        self.assertIsNone(result["landed_total"])
        self.assertEqual(result["currency"], "INR")


if __name__ == "__main__":
    unittest.main(verbosity=2)
