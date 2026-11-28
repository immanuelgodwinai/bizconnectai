import test from "node:test";
import assert from "node:assert/strict";

import {
  validateQuotation,
  registerActions
} from "../agents/sites/buyer_coordinator/purchase-actions.js";

function validQuote() {
  const now = Date.now();

  return {
    quotation_id: "DEMO-Q-" +
      crypto.randomUUID().replaceAll("-", "").toUpperCase(),
    supplier_id: "demo_packaging_002",
    supplier_name: "Demo Value Packaging",
    product_id: "VALUE-BOX-001",
    product_name: "3-Ply Corrugated Box",
    quantity: 5000,
    currency: "INR",
    unit_price: 16,
    product_subtotal: 80000,
    delivery_city: "Chennai",
    delivery_lead_time_days: 9,
    issued_at: new Date(now - 1000).toISOString(),
    valid_until: new Date(now - 1000 + 86400000).toISOString(),
    is_demo: true,
    binding: false,
    gst_included: false,
    delivery_charges_included: false
  };
}

test("Valid quotation accepted", () => {
  assert.equal(validateQuotation(validQuote()).ok, true);
});

const invalidCases = [
  ["Invalid reference", { quotation_id: "FAKE-123" }],
  ["Incorrect subtotal", { product_subtotal: 70000 }],
  ["Zero quantity", { quantity: 0 }],
  ["Negative quantity", { quantity: -1 }],
  ["Fractional quantity", { quantity: 1.5 }],
  ["Negative price", { unit_price: -16 }],
  ["Invalid currency", { currency: "USD" }],
  ["Unsupported city", { delivery_city: "Mumbai" }],
  ["Supplier mismatch", { supplier_name: "Unknown Supplier" }],
  ["Product mismatch", { product_id: "BOX-001" }],
  ["Non-demo quotation", { is_demo: false }],
  ["Binding quotation", { binding: true }],
  ["Incorrect GST terms", { gst_included: true }],
  ["Incorrect freight terms", { delivery_charges_included: true }],
  ["Invalid lead time", { delivery_lead_time_days: 0 }],
  ["Invalid date", { valid_until: "invalid" }]
];

for (const [name, changes] of invalidCases) {
  test(name + " refused", () => {
    assert.equal(
      validateQuotation({ ...validQuote(), ...changes }).ok,
      false
    );
  });
}

test("Expired quotation refused", () => {
  const q = validQuote();

  q.issued_at = new Date(Date.now() - 172800000).toISOString();
  q.valid_until = new Date(Date.now() - 86400000).toISOString();

  assert.equal(validateQuotation(q).ok, false);
});

test("Future quotation refused", () => {
  const q = validQuote();

  q.issued_at = new Date(Date.now() + 60000).toISOString();
  q.valid_until = new Date(Date.now() + 86460000).toISOString();

  assert.equal(validateQuotation(q).ok, false);
});

let action;

registerActions({
  register(definition) {
    action = definition;
  }
});

test("Action classified as irreversible and local-only", () => {
  assert.equal(action.effect, "irreversible");
  assert.equal(action.availability, "local-only");
});

test("Approval flag absent from action schema", () => {
  assert.equal(action.inputSchema.additionalProperties, false);
  assert.equal(
    Object.hasOwn(action.inputSchema.properties, "approved"),
    false
  );
});

test("Valid execution generates simulation-only receipt", async () => {
  const result = await action.execute(
    validQuote(),
    { requestId: "test-001" }
  );

  assert.equal(result.ok, true);
  assert.equal(result.status, "simulated_purchase_completed");
  assert.equal(result.real_order_created, false);
  assert.equal(result.payment_processed, false);
  assert.equal(result.stock_reserved, false);
  assert.equal(result.landed_total, null);
  assert.match(result.receipt_id, /^DEMO-PO-/);
});

test("Duplicate quotation execution refused", async () => {
  const q = validQuote();

  const first = await action.execute(
    q, { requestId: "test-002" }
  );

  const second = await action.execute(
    q, { requestId: "test-003" }
  );

  assert.equal(first.ok, true);
  assert.equal(second.ok, false);
});

test("Invalid quotation cannot generate receipt", async () => {
  const q = validQuote();
  q.product_subtotal = 1;

  const result = await action.execute(
    q, { requestId: "test-004" }
  );

  assert.equal(result.ok, false);
  assert.equal(result.receipt_id, undefined);
});
