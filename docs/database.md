# Initial Database Design

## Core entities

### Organization

- `tenants`, `branches`, `warehouses`
- `users`, `roles`, `role_permissions`, `user_roles`
- `audit_logs`

### Accounting

- `currencies`, `exchange_rates`
- `accounts`, `account_categories`, `fiscal_years`, `fiscal_periods`
- `journals`, `journal_lines`
- `tax_codes`, `tax_rates`
- `bank_accounts`, `bank_transactions`, `bank_reconciliations`
- `fixed_assets`, `asset_depreciations`
- `payroll_runs`, `payroll_entries`

### Parties

- `customers`, `customer_addresses`, `customer_contacts`
- `suppliers`, `supplier_addresses`, `supplier_contacts`
- `customer_credit_limits`

### Catalog and inventory

- `products`, `product_barcodes`, `product_uoms`
- `categories`, `brands`, `warehouses`
- `batches`, `batch_stock`, `stock_movements`
- `stock_reservations`, `stock_transfers`, `stock_adjustments`

### Sales and purchasing

- `sales_orders`, `sales_order_lines`
- `invoices`, `invoice_lines`, `invoice_tax_lines`
- `sales_returns`, `sales_return_lines`
- `receipts`, `receipt_lines`
- `purchase_orders`, `purchase_order_lines`
- `supplier_invoices`, `supplier_invoice_lines`, `supplier_returns`

## Required shared columns

Every tenant-owned table should include:

- `tenant_id uuid NOT NULL`
- `created_at timestamptz NOT NULL`
- `created_by uuid NOT NULL`
- `updated_at timestamptz`
- `updated_by uuid`
- `row_version bigint NOT NULL DEFAULT 0`
- `is_deleted boolean NOT NULL DEFAULT FALSE`

Financial and stock documents should include:

- `document_number`
- `status`
- `document_date`
- `posting_date`
- `posted_at`
- `posted_by`
- `idempotency_key`

## Index baseline

- Unique `(tenant_id, document_number)` on every numbered document
- Unique `(tenant_id, code)` on products and accounts
- Unique `(tenant_id, branch_id, name)` on branches
- `(tenant_id, customer_id, document_date)` on invoices
- `(tenant_id, supplier_id, document_date)` on supplier invoices
- `(tenant_id, warehouse_id, product_id)` on batch stock
- `(tenant_id, batch_id, expiry_date)` for FEFO selection
- `(tenant_id, product_id, posting_date)` on stock movements

## Immutability

After posting, document headers and accounting lines are not edited. Corrections create credit notes, debit notes or reversing journal entries.
