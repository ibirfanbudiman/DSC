# DSC — MyBOS and CorSite

Private repository for the Dynamic Supreme business operating system.

## MVP foundation

This repository starts the MyBOS MVP foundation based on the approved BRD:

- MyBOS business operations platform
- CorSite corporate website and customer portal
- PostgreSQL database
- Docker-based local development

## Local start

1. Copy `.env.example` to `.env`.
2. Run `docker compose up -d`.
3. PostgreSQL is exposed locally on port `5432`.

The application services will be added in the next implementation increment.
