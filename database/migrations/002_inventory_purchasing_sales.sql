CREATE TABLE products (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id uuid NOT NULL,
    sku varchar(80) NOT NULL,
    name varchar(250) NOT NULL,
    category varchar(120),
    base_uom varchar(30) NOT NULL,
    barcode varchar(100),
    trade_price_paisa bigint NOT NULL DEFAULT 0,
    regular_discount_percent numeric(7,4) NOT NULL DEFAULT 0,
    reorder_level numeric(18,3) NOT NULL DEFAULT 0,
    shelf_life_days integer,
    is_active boolean NOT NULL DEFAULT TRUE,
    created_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid NOT NULL,
    row_version bigint NOT NULL DEFAULT 0,
    UNIQUE (tenant_id, sku),
    CHECK (trade_price_paisa >= 0),
    CHECK (regular_discount_percent >= 0 AND regular_discount_percent <= 100),
    CHECK (reorder_level >= 0)
);

CREATE TABLE suppliers (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id uuid NOT NULL,
    code varchar(50) NOT NULL,
    name varchar(250) NOT NULL,
    ntn varchar(40),
    strn varchar(40),
    phone varchar(40),
    email varchar(254),
    is_active boolean NOT NULL DEFAULT TRUE,
    UNIQUE (tenant_id, code)
);

CREATE TABLE customers (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id uuid NOT NULL,
    code varchar(50) NOT NULL,
    name varchar(250) NOT NULL,
    ntn varchar(40),
    strn varchar(40),
    phone varchar(40),
    credit_limit_paisa bigint NOT NULL DEFAULT 0,
    credit_days integer NOT NULL DEFAULT 0,
    is_active boolean NOT NULL DEFAULT TRUE,
    UNIQUE (tenant_id, code),
    CHECK (credit_limit_paisa >= 0),
    CHECK (credit_days >= 0)
);

CREATE TABLE batches (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id uuid NOT NULL,
    product_id uuid NOT NULL REFERENCES products(id),
    batch_number varchar(100) NOT NULL,
    manufactured_on date,
    expires_on date NOT NULL,
    supplier_id uuid REFERENCES suppliers(id),
    created_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (tenant_id, product_id, batch_number),
    CHECK (manufactured_on IS NULL OR manufactured_on <= expires_on)
);

CREATE TABLE stock_balances (
    tenant_id uuid NOT NULL,
    warehouse_id uuid NOT NULL,
    product_id uuid NOT NULL REFERENCES products(id),
    batch_id uuid NOT NULL REFERENCES batches(id),
    quantity numeric(18,3) NOT NULL DEFAULT 0,
    average_cost_paisa bigint NOT NULL DEFAULT 0,
    updated_at timestamptz NOT NULL DEFAULT now(),
    row_version bigint NOT NULL DEFAULT 0,
    PRIMARY KEY (tenant_id, warehouse_id, product_id, batch_id),
    CHECK (quantity >= 0),
    CHECK (average_cost_paisa >= 0)
);

CREATE TABLE stock_movements (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id uuid NOT NULL,
    warehouse_id uuid NOT NULL,
    product_id uuid NOT NULL REFERENCES products(id),
    batch_id uuid NOT NULL REFERENCES batches(id),
    movement_type varchar(30) NOT NULL,
    quantity_delta numeric(18,3) NOT NULL,
    unit_cost_paisa bigint NOT NULL DEFAULT 0,
    extended_cost_paisa bigint NOT NULL DEFAULT 0,
    source_type varchar(40) NOT NULL,
    source_id uuid NOT NULL,
    posting_date date NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid NOT NULL,
    CHECK (quantity_delta <> 0),
    CHECK (unit_cost_paisa >= 0),
    CHECK (extended_cost_paisa >= 0)
);

CREATE TABLE purchase_orders (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id uuid NOT NULL,
    supplier_id uuid NOT NULL REFERENCES suppliers(id),
    warehouse_id uuid NOT NULL,
    document_number varchar(50) NOT NULL,
    order_date date NOT NULL,
    expected_date date,
    status varchar(20) NOT NULL DEFAULT 'Draft',
    notes varchar(1000),
    created_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid NOT NULL,
    UNIQUE (tenant_id, document_number)
);

CREATE TABLE purchase_order_lines (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id uuid NOT NULL,
    purchase_order_id uuid NOT NULL REFERENCES purchase_orders(id),
    product_id uuid NOT NULL REFERENCES products(id),
    ordered_quantity numeric(18,3) NOT NULL,
    received_quantity numeric(18,3) NOT NULL DEFAULT 0,
    trade_price_paisa bigint NOT NULL,
    regular_discount_percent numeric(7,4) NOT NULL DEFAULT 0,
    CHECK (ordered_quantity > 0),
    CHECK (received_quantity >= 0 AND received_quantity <= ordered_quantity),
    CHECK (trade_price_paisa >= 0),
    CHECK (regular_discount_percent >= 0 AND regular_discount_percent <= 100)
);

CREATE TABLE goods_receipts (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id uuid NOT NULL,
    purchase_order_id uuid REFERENCES purchase_orders(id),
    supplier_id uuid NOT NULL REFERENCES suppliers(id),
    warehouse_id uuid NOT NULL,
    document_number varchar(50) NOT NULL,
    receipt_date date NOT NULL,
    status varchar(20) NOT NULL DEFAULT 'Draft',
    idempotency_key varchar(100) NOT NULL,
    posted_at timestamptz,
    posted_by uuid,
    UNIQUE (tenant_id, document_number),
    UNIQUE (tenant_id, idempotency_key)
);

CREATE TABLE goods_receipt_lines (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id uuid NOT NULL,
    goods_receipt_id uuid NOT NULL REFERENCES goods_receipts(id),
    product_id uuid NOT NULL REFERENCES products(id),
    batch_id uuid NOT NULL REFERENCES batches(id),
    quantity numeric(18,3) NOT NULL,
    trade_price_paisa bigint NOT NULL,
    regular_discount_percent numeric(7,4) NOT NULL DEFAULT 0,
    tax_code_id uuid REFERENCES tax_codes(id),
    CHECK (quantity > 0),
    CHECK (trade_price_paisa >= 0),
    CHECK (regular_discount_percent >= 0 AND regular_discount_percent <= 100)
);

CREATE TABLE sales_orders (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id uuid NOT NULL,
    customer_id uuid NOT NULL REFERENCES customers(id),
    warehouse_id uuid NOT NULL,
    document_number varchar(50) NOT NULL,
    order_date date NOT NULL,
    status varchar(20) NOT NULL DEFAULT 'Draft',
    idempotency_key varchar(100) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    created_by uuid NOT NULL,
    UNIQUE (tenant_id, document_number),
    UNIQUE (tenant_id, idempotency_key)
);

CREATE TABLE sales_order_lines (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id uuid NOT NULL,
    sales_order_id uuid NOT NULL REFERENCES sales_orders(id),
    product_id uuid NOT NULL REFERENCES products(id),
    quantity numeric(18,3) NOT NULL,
    trade_price_paisa bigint NOT NULL,
    regular_discount_percent numeric(7,4) NOT NULL DEFAULT 0,
    scheme_discount_paisa bigint NOT NULL DEFAULT 0,
    tax_code_id uuid REFERENCES tax_codes(id),
    CHECK (quantity > 0),
    CHECK (trade_price_paisa >= 0),
    CHECK (regular_discount_percent >= 0 AND regular_discount_percent <= 100),
    CHECK (scheme_discount_paisa >= 0)
);

CREATE TABLE sales_invoices (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id uuid NOT NULL,
    customer_id uuid NOT NULL REFERENCES customers(id),
    sales_order_id uuid REFERENCES sales_orders(id),
    warehouse_id uuid NOT NULL,
    document_number varchar(50) NOT NULL,
    invoice_date date NOT NULL,
    due_date date,
    status varchar(20) NOT NULL DEFAULT 'Draft',
    subtotal_paisa bigint NOT NULL DEFAULT 0,
    tax_paisa bigint NOT NULL DEFAULT 0,
    withholding_paisa bigint NOT NULL DEFAULT 0,
    total_paisa bigint NOT NULL DEFAULT 0,
    idempotency_key varchar(100) NOT NULL,
    posted_at timestamptz,
    posted_by uuid,
    UNIQUE (tenant_id, document_number),
    UNIQUE (tenant_id, idempotency_key),
    CHECK (subtotal_paisa >= 0 AND tax_paisa >= 0 AND withholding_paisa >= 0)
);

CREATE TABLE sales_invoice_lines (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id uuid NOT NULL,
    sales_invoice_id uuid NOT NULL REFERENCES sales_invoices(id),
    product_id uuid NOT NULL REFERENCES products(id),
    batch_id uuid NOT NULL REFERENCES batches(id),
    quantity numeric(18,3) NOT NULL,
    trade_price_paisa bigint NOT NULL,
    regular_discount_percent numeric(7,4) NOT NULL DEFAULT 0,
    scheme_discount_paisa bigint NOT NULL DEFAULT 0,
    tax_code_id uuid REFERENCES tax_codes(id),
    unit_cost_paisa bigint NOT NULL DEFAULT 0,
    line_net_paisa bigint NOT NULL,
    tax_paisa bigint NOT NULL DEFAULT 0,
    CHECK (quantity > 0),
    CHECK (trade_price_paisa >= 0 AND unit_cost_paisa >= 0),
    CHECK (regular_discount_percent >= 0 AND regular_discount_percent <= 100),
    CHECK (scheme_discount_paisa >= 0 AND line_net_paisa >= 0 AND tax_paisa >= 0)
);

CREATE TABLE supplier_bills (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id uuid NOT NULL,
    supplier_id uuid NOT NULL REFERENCES suppliers(id),
    goods_receipt_id uuid REFERENCES goods_receipts(id),
    document_number varchar(50) NOT NULL,
    supplier_invoice_number varchar(100) NOT NULL,
    invoice_date date NOT NULL,
    due_date date,
    status varchar(20) NOT NULL DEFAULT 'Draft',
    subtotal_paisa bigint NOT NULL DEFAULT 0,
    tax_paisa bigint NOT NULL DEFAULT 0,
    withholding_paisa bigint NOT NULL DEFAULT 0,
    total_paisa bigint NOT NULL DEFAULT 0,
    idempotency_key varchar(100) NOT NULL,
    posted_at timestamptz,
    posted_by uuid,
    UNIQUE (tenant_id, document_number),
    UNIQUE (tenant_id, idempotency_key)
);

CREATE TABLE supplier_bill_lines (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id uuid NOT NULL,
    supplier_bill_id uuid NOT NULL REFERENCES supplier_bills(id),
    product_id uuid NOT NULL REFERENCES products(id),
    quantity numeric(18,3) NOT NULL,
    trade_price_paisa bigint NOT NULL,
    regular_discount_percent numeric(7,4) NOT NULL DEFAULT 0,
    tax_code_id uuid REFERENCES tax_codes(id),
    line_net_paisa bigint NOT NULL,
    tax_paisa bigint NOT NULL DEFAULT 0,
    CHECK (quantity > 0 AND trade_price_paisa >= 0),
    CHECK (regular_discount_percent >= 0 AND regular_discount_percent <= 100),
    CHECK (line_net_paisa >= 0 AND tax_paisa >= 0)
);

CREATE INDEX idx_stock_fefo ON batches (tenant_id, product_id, expires_on, id);
CREATE INDEX idx_stock_movements_ledger ON stock_movements (tenant_id, warehouse_id, product_id, posting_date);
CREATE INDEX idx_invoices_customer_date ON sales_invoices (tenant_id, customer_id, invoice_date);
CREATE INDEX idx_bills_supplier_date ON supplier_bills (tenant_id, supplier_id, invoice_date);
CREATE INDEX idx_purchase_orders_supplier_date ON purchase_orders (tenant_id, supplier_id, order_date);

-- FEFO candidate selection. Call within a transaction after locking the matching stock rows.
-- Exclude expired stock and non-positive balances. The caller must enforce branch/warehouse access.
-- SELECT bs.batch_id, bs.quantity, b.expires_on
-- FROM stock_balances bs JOIN batches b ON b.id = bs.batch_id
-- WHERE bs.tenant_id = $1 AND bs.warehouse_id = $2 AND bs.product_id = $3
--   AND bs.quantity > 0 AND b.expires_on >= $4
-- ORDER BY b.expires_on ASC, b.batch_number ASC
-- FOR UPDATE OF bs;
