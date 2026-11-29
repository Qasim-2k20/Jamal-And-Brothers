# Inventory, Purchasing and Sales

## Inventory

- Products are identified by tenant-scoped SKU and may have multiple barcodes and units of measure.
- Stock is tracked by warehouse, product and batch.
- Batches store batch number and manufacturing/expiry dates.
- FEFO picks eligible on-hand batches by earliest expiry, excluding expired/empty stock.
- Inventory valuation uses perpetual moving weighted average by product and warehouse; issue cost is captured on the stock movement/invoice line.
- Stock changes are append-only movements. Balance rows are maintained transactionally and can be rebuilt from the movement ledger.
- Negative stock is prohibited at posting.

## Trade price and discount

```text
Regular line amount = quantity × trade price
Regular discount = regular line amount × regular discount percentage
Net line amount = regular line amount − regular discount − scheme discount
Tax = configured tax calculation on the applicable taxable base
```

All persisted monetary amounts use integer paisa. Percentage calculations use decimal arithmetic and a documented rounding rule (round half away from zero to the nearest paisa).

## Purchasing flow

1. Create supplier purchase order.
2. Receive against the order or create an ad-hoc goods receipt.
3. Capture batch, expiry, quantity, trade price, regular discount and tax code.
4. Validate expiry and received quantity.
5. On receipt posting, write stock movement and update weighted-average cost atomically.
6. Record supplier bill for accrual and applicable input tax/withholding.
7. Post AP and journal lines; link bill and receipt for reconciliation.

## Sales flow

1. Create customer order and validate active status and credit availability.
2. Reserve stock if order policy requires it.
3. At dispatch, allocate eligible batches using FEFO under row locks.
4. Calculate trade price less regular discount, applicable schemes and configured tax.
5. Post invoice, stock issue, COGS, AR, tax and withholding journal entries atomically.
6. Record receipts and allocate customer collections to invoices.

## Safety and audit

- Draft documents can be edited; posted documents cannot.
- Corrections use returns, credit/debit notes or reversal documents.
- Posting APIs require idempotency keys and optimistic concurrency checks.
- A transaction must validate all tenant, branch, period, credit and inventory boundaries before committing.
- Duplicate external document references are checked within the tenant.

## Open decisions before production

Confirm expiry behavior for near-expiry stock, whether negative stock is ever allowed, discount stacking order, tax-inclusive/exclusive pricing rules, and the precise tax treatment for each product/customer category with a Pakistan tax adviser.
