# ADR-002: Service decomposition & boundaries for MVP
Date: 2025-09-01
Status: Accepted

## Context
We must ship a payroll-focused MVP with Remita integration in ~60 days. Too many services will slow us; too few will tangle responsibilities.

## Decision
Six services + gateway:
- **gateway**: Spring Cloud Gateway; OIDC login; routing; cross-cutting concerns
- **org-service**: Organization/Department reference data (admin CRUD)
- **employee-service**: Employee profile, employment terms, bank info; `GET /me` for ESS
- **payroll-service**: Calendars/periods, salary structures, PAYE/pension/NHF calculators, payslips, runs
- **payment-service**: Remita (bulk salary/statutory), webhooks, reconciliation, retries/outbox
- **reporting-service**: Read models, aggregated reports, statutory exports (CSV/XLSX)

**Rules**
- Each service owns its **Postgres** DB; no shared DB
- Cross-service references are **opaque UUIDs** (no cross-DB FKs)
- Interactions are **REST** for now; payments triggered by an internal **event contract** (see events.md)
- “Not my job” lists documented per service to prevent scope creep

**Out of MVP**: procurement & e-invoicing (will land in Phase 2).

## Consequences
**Positive**
- Clear ownership -> simpler reasoning and deployment
- Keeps payment compliance isolated from payroll math
- Reporting is decoupled via read models

**Negative**
- Some duplication of reference data across services
- Cross-service queries require reporting-service or API orchestration

## Follow-ups
- Maintain the service map & boundaries in `docs/architecture/`
- Revisit decomposition after MVP load/perf data
