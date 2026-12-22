# MyBOS Application Foundation

## Services

- PostgreSQL: port 5432
- NocoBase/NocoCRM admin application: port 13000
- MyBOS API service: port 3000

## Local URLs

- MyBOS admin: http://localhost:13000
- API health: http://localhost:3000/health
- Management KPI API: http://localhost:3000/api/v1/kpi/management

## First startup

1. Copy `.env.example` to `.env` and replace both application keys with long random values.
2. Ensure PostgreSQL migrations have been run.
3. Run `docker compose up -d --build`.
4. Open MyBOS admin at `http://localhost:13000` and complete the initial NocoBase administrator setup.

The API currently exposes read-only foundation endpoints. Authentication, customer portal authorization, rate limiting, and write endpoints will be added before production use.
