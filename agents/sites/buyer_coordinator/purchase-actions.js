const completedPurchases = new Map();

const inputSchema = {
  type: "object",
  additionalProperties: false,
  properties: {
    quotation_id: {
      type: "string",
      minLength: 39,
      maxLength: 39
    },
    supplier_id: {
      type: "string",
      enum: [
        "demo_packaging_001",
        "demo_packaging_002",
        "demo_packaging_003"
      ]
    },
    supplier_name: {
      type: "string",
      minLength: 1,
      maxLength: 100
    },
    product_id: {
      type: "string",
      minLength: 1,
      maxLength: 80
    },
    product_name: {
      type: "string",
      minLength: 1,
      maxLength: 150
    },
    quantity: {
      type: "integer",
      minimum: 1,
      maximum: 1000000
    },
    currency: {
      type: "string",
      enum: ["INR"]
    },
    unit_price: {
      type: "number",
      minimum: 0.01,
      maximum: 1000000
    },
    product_subtotal: {
      type: "number",
      minimum: 0.01,
      maximum: 1000000000000
    },
    delivery_city: {
      type: "string",
      enum: ["Chennai"]
    },
    delivery_lead_time_days: {
      type: "integer",
      minimum: 1,
      maximum: 365
    },
    issued_at: {
      type: "string",
      maxLength: 50
    },
    valid_until: {
      type: "string",
      maxLength: 50
    },
    is_demo: {
      type: "boolean",
      enum: [true]
    },
    binding: {
      type: "boolean",
      enum: [false]
    },
    gst_included: {
      type: "boolean",
      enum: [false]
    },
    delivery_charges_included: {
      type: "boolean",
      enum: [false]
    }
  }
};

inputSchema.required = Object.keys(inputSchema.properties);

function refuse(reason) {
  return {
    ok: false,
    status: "purchase_refused",
    reason,
    real_order_created: false,
    payment_processed: false
  };
}

export function validateQuotation(q, now = Date.now()) {

  if (!q || typeof q !== "object") {
    return refuse("Missing quotation.");
  }

  if (!/^DEMO-Q-[A-F0-9]{32}$/.test(q.quotation_id)) {
    return refuse("Invalid demonstration quotation reference.");
  }

  if (q.is_demo !== true || q.binding !== false) {
    return refuse("Only non-binding demonstration quotations are supported.");
  }

  if (
    q.currency !== "INR" ||
    q.gst_included !== false ||
    q.delivery_charges_included !== false
  ) {
    return refuse("Invalid commercial terms.");
  }

  if (
    !Number.isSafeInteger(q.quantity) ||
    q.quantity <= 0 ||
    q.quantity > 1000000
  ) {
    return refuse("Invalid quantity.");
  }

  if (
    !Number.isFinite(q.unit_price) ||
    !Number.isFinite(q.product_subtotal) ||
    q.unit_price <= 0 ||
    q.product_subtotal <= 0
  ) {
    return refuse("Invalid quotation price.");
  }

  const unitPaise = Math.round(q.unit_price * 100);
  const subtotalPaise = Math.round(q.product_subtotal * 100);

  if (
    !Number.isSafeInteger(unitPaise * q.quantity) ||
    Math.abs(q.unit_price * 100 - unitPaise) > 0.00001 ||
    Math.abs(q.product_subtotal * 100 - subtotalPaise) > 0.00001 ||
    unitPaise * q.quantity !== subtotalPaise
  ) {
    return refuse("Quotation subtotal does not match quantity and unit price.");
  }

  const issued = Date.parse(q.issued_at);
  const expiry = Date.parse(q.valid_until);

  if (!Number.isFinite(issued) || !Number.isFinite(expiry)) {
    return refuse("Invalid quotation dates.");
  }

  if (issued > now || expiry <= now) {
    return refuse("Quotation is expired or not yet valid.");
  }

  if (expiry - issued !== 86400000) {
    return refuse("Invalid demonstration quotation validity period.");
  }

  const suppliers = {
    demo_packaging_001: {
      name: "Demo Packaging Solutions",
      prefix: "BOX-"
    },
    demo_packaging_002: {
      name: "Demo Value Packaging",
      prefix: "VALUE-BOX-"
    },
    demo_packaging_003: {
      name: "Demo Express Packaging",
      prefix: "EXPRESS-BOX-"
    }
  };

  const supplier = suppliers[q.supplier_id];

  if (
    !supplier ||
    supplier.name !== q.supplier_name ||
    typeof q.product_id !== "string" ||
    !["001", "002", "003"].some(
      id => q.product_id === supplier.prefix + id
    )
  ) {
    return refuse("Supplier or product identity mismatch.");
  }

  if (q.delivery_city !== "Chennai") {
    return refuse("Unsupported delivery city.");
  }

  if (
    !Number.isInteger(q.delivery_lead_time_days) ||
    q.delivery_lead_time_days <= 0
  ) {
    return refuse("Invalid delivery lead time.");
  }

  return { ok: true };
}

export function registerActions(actions) {

  actions.register({
    name: "simulate_purchase",
    description:
      "Simulate a non-binding demonstration purchase. " +
      "No real order, payment or stock reservation. " +
      "GST and delivery charges are excluded. " +
      "Human confirmation is required before execution.",
    effect: "irreversible",
    availability: "local-only",
    inputSchema,

    execute: async (quotation, context) => {

      const validation = validateQuotation(quotation);

      if (!validation.ok) {
        return validation;
      }

      if (completedPurchases.has(quotation.quotation_id)) {
        return refuse("This quotation has already been used.");
      }

      const receipt = {
        ok: true,
        status: "simulated_purchase_completed",
        receipt_id: "DEMO-PO-" + crypto.randomUUID(),
        request_id: context.requestId,
        quotation_id: quotation.quotation_id,
        supplier: quotation.supplier_name,
        product_id: quotation.product_id,
        product_name: quotation.product_name,
        quantity: quotation.quantity,
        currency: quotation.currency,
        unit_price: quotation.unit_price,
        product_subtotal: quotation.product_subtotal,
        delivery_city: quotation.delivery_city,
        delivery_lead_time_days: quotation.delivery_lead_time_days,
        gst_included: false,
        delivery_charges_included: false,
        landed_total: null,
        completed_at: new Date().toISOString(),
        is_demo: true,
        real_order_created: false,
        payment_processed: false,
        stock_reserved: false
      };

      completedPurchases.set(
        quotation.quotation_id,
        receipt
      );

      return receipt;
    }
  });
}
