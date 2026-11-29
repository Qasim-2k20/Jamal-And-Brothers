# Architecture

## Style

The system starts as a modular monolith. This provides strong transaction boundaries for accounting and inventory while avoiding premature microservice operational complexity.

## Modules

- Identity and authorization
- Organization and branch management
- Chart of accounts and fiscal periods
- CRM and customer credit
- Suppliers and purchasing
- Product and batch inventory
- Sales and route operations
- Tax and Pakistan statutory configuration
- Accounts receivable and payable
- Payroll and fixed assets
- Integrations and document storage
- Reporting and audit

## Layering

```text
Web / API / Integrations
        |
Application use cases
        |
Domain entities and policies
        |
PostgreSQL + storage + external adapters
```

## Transaction rule

Sales posting, purchasing receipt posting, inventory posting and accounting journal creation must commit atomically in one database transaction. Posted stock and financial records are immutable. Corrections use reversal or replacement records.

## Data isolation

Every tenant record includes `tenant_id`. Branch-specific records include `branch_id` or `warehouse_id`. A global authorization filter prevents accidental cross-tenant and cross-branch reads.

## Costing

Inventory maintains an opening and running weighted-average unit cost per product and warehouse. When goods are received, quantity and value update together. Issue cost is calculated at the valuation date and stored on each stock movement.

## API conventions

- REST with resource-oriented routes
- API versioning under `/api/v1`
- UTC timestamps in ISO 8601 format
- PKR as the system base currency; optional transaction currency support
- Idempotency keys on financial postings
- Pagination and optimistic concurrency
- RFC 7807 problem responses

## Deployment

Docker Compose supports local development. Production uses containers on Azure Container Apps or Azure App Service, Azure Database for PostgreSQL, Azure Blob Storage, Redis and Application Insights.

## Resilience

- Database migrations on controlled startup or CI/CD
- Outbox events for integration and notification delivery
- Retry policies for external providers
- Row and document locking for concurrent posting
- Automated daily database backups and point-in-time restore
