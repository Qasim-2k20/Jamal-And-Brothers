# Accounting Core

## Scope

The accounting core is implemented with:

- PKR as the only currency
- Calendar fiscal year
- Accrual accounting
- Opening balances
- General ledger and journal reversals
- Accounts receivable and payable
- Configurable GST/Sales Tax and withholding tax
- Net trade pricing: trade price minus regular discount
- Weighted-average inventory valuation

## Posting conventions

Every posted accounting document:

1. Uses an idempotency key.
2. Requires an open fiscal period.
3. Creates balanced debit and credit journal lines.
4. Stores the original document and posting date.
5. Uses reversal entries for corrections.
6. Runs in one database transaction with inventory and tax calculations.

## Trade-price calculation

```text
Trade price
- Regular discount
= Gross transaction amount before additional schemes or taxes

Gross transaction amount
+ GST/Sales Tax
- Withholding tax where applicable
= Customer or supplier settlement amount
```

## Pakistan tax fields

Each tax configuration includes:

- Tax code and name
- Tax registration number
- Registration province/region
- Tax nature: GST/Sales Tax or withholding tax
- Current and effective-dated rates
- FBR or provincial scope
- Purchase/sale applicability
- Output or input tax account
- Withholding payable/recoverable account

## Initial chart of accounts

| Code | Account | Type |
|---|---|---|
| 1000 | Cash and Bank | Asset |
| 1100 | Accounts Receivable | Asset |
| 1200 | Inventory | Asset |
| 1300 | Input GST/Sales Tax | Asset |
| 2000 | Accounts Payable | Liability |
| 2100 | Output GST/Sales Tax | Liability |
| 2200 | Withholding Tax Payable | Liability |
| 3000 | Capital and Reserves | Equity |
| 4000 | Sales Revenue | Revenue |
| 4100 | Sales Discounts | Contra-revenue |
| 5000 | Cost of Goods Sold | Expense |
| 5100 | Inventory Adjustment | Expense |
| 6000 | Operating Expenses | Expense |

## Opening balances

Opening balances use a dedicated opening journal dated on the first fiscal-period day. Retained earnings or opening-equity is the balancing account. Opening journals are immutable after approval.

## Entity baseline

- `accounts`
- `fiscal_years`
- `fiscal_periods`
- `journals`
- `journal_lines`
- `tax_codes`
- `tax_rates`
- `customer_invoices`
- `supplier_bills`
- `payment_allocations`
- `withholding_certificates`
- `opening_balances`
