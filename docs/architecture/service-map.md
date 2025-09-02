# Service Map (MVP)

This MVP uses six services plus a gateway. Each service owns its domain data and exposes a small, well-defined API.

- **gateway** — Spring Cloud Gateway. Routes requests, handles OIDC login (Keycloak) for Admin/ESS UI, applies cross-cutting concerns (rate limiting later). Owns no data.
- **org-service** — Organization & Department reference data. CRUD for admins. Other services use IDs only (no cross-DB FK).
- **employee-service** — Employee profile, employment terms, bank info. Links to Keycloak `userId` (realm `payroll-proc`), provides `GET /me` for ESS.
- **payroll-service** — Payroll calendars/periods, salary structures, calculators (PAYE/Pension/NHF), payslips, payroll runs. Emits events for payments.
- **payment-service** — Remita integration (bulk salary & statutory remittances), webhooks, reconciliation, retries/outbox. Internal/admin-facing endpoints only.
- **reporting-service** — Read models, aggregated reports, statutory exports (CSV/XLSX). No writes to sources of truth.

**Out of MVP:** procurement & e-invoicing (Phase 2).
