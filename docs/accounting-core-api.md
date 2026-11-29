# Accounting Core API

## Accounts

- `GET /api/v1/accounts`
- `POST /api/v1/accounts`
- `PATCH /api/v1/accounts/{id}`
- `GET /api/v1/accounts/{id}/ledger`

## Fiscal periods

- `POST /api/v1/fiscal-years`
- `GET /api/v1/fiscal-periods`
- `POST /api/v1/fiscal-periods/{id}/close`
- `POST /api/v1/fiscal-periods/{id}/reopen`

## Journals

- `POST /api/v1/journals`
- `POST /api/v1/journals/{id}/post`
- `POST /api/v1/journals/{id}/reverse`
- `GET /api/v1/journals/{id}`

## Opening balances

- `POST /api/v1/opening-balances/import`
- `POST /api/v1/opening-balances/{fiscalYearId}/approve`
- `POST /api/v1/opening-balances/{fiscalYearId}/post`

## Tax

- `GET /api/v1/tax-codes`
- `POST /api/v1/tax-codes`
- `POST /api/v1/tax-codes/{id}/rates`
- `POST /api/v1/tax/calculations/preview`

All financial endpoints require an idempotency key and the `posting` permission. Read endpoints require an appropriate accounting read permission.
