# Jamal & Brothers Accounting Software

Cloud-based FMCG distribution and accounting platform for Pakistan.

## Initial scope

- One branch and warehouse
- 100 users
- 20,000 products
- 5,000 customers
- 500 suppliers
- 20,000 invoices per month
- Perpetual inventory
- Weighted-average costing
- Accrual accounting
- Pakistan PKR tax and statutory configuration

## Technology stack

- ASP.NET Core 10 Web API
- React 19 and TypeScript
- PostgreSQL 17
- Entity Framework Core
- ASP.NET Identity with JWT bearer authentication
- Redis for distributed caching and rate limiting
- Docker Compose for local development
- Azure-ready deployment with managed PostgreSQL, Blob Storage and Application Insights

## Repository structure

```text
src/
  api/Jabal.Api/                 API host and endpoints
  backend/Jabal.Application/     Application services and contracts
  backend/Jabal.Domain/          Domain entities and policies
  backend/Jabal.Infrastructure/  EF Core, security and external services
  web/Jabal.Web/                 React web application
migrations/                      Database migration documentation
architecture/                    Architecture and security documentation
docker-compose.yml
```

## Quick start

Requirements:

- Docker Desktop
- .NET 10 SDK
- Node.js 22+

```bash
docker compose up --build
```

API documentation: `http://localhost:8080/swagger`
Web application: `http://localhost:5173`

## Security baseline

- Tenant and branch isolation in every data query
- Argon2 password hashing through ASP.NET Identity
- JWT access tokens and rotating refresh tokens
- MFA-ready authentication model
- Role and permission authorization
- Immutable audit records
- TLS terminated at the reverse proxy or cloud load balancer
- Secrets supplied through environment variables or a secret manager
