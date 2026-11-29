# Jamal & Brothers Local Preview

## Start everything

```bash
docker compose up --build
```

Open:

- Web preview: http://localhost:5173
- API preview: http://localhost:8080/api/v1/preview
- Health check: http://localhost:8080/api/v1/health
- Swagger: http://localhost:8080/swagger

## Stop

```bash
docker compose down
```

To remove database data:

```bash
docker compose down -v
```
