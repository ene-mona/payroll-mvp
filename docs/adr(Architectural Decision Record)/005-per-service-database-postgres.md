# ADR-005: Per-service database — Postgres
Date: 2025-09-01
Status: Accepted

## Context
Microservices need independent persistence to avoid tight coupling and enable autonomous deployments.

## Decision
- Each service has its own **Postgres** schema/database
- Migrations via **Flyway**
- Integration tests via **Testcontainers**
- Cross-service references stored as **UUIDs** (no cross-DB foreign keys)
- Reporting uses **read models** (reporting-service), not cross-DB joins

## Consequences
**Positive**
- Strong ownership boundaries; safer independent releases
- Schema changes scoped to the owning service
- Easier to scale/write models per service

**Negative**
- Duplicated reference data at the edges
- Complex cross-service queries must go through reporting-service or APIs

## Alternatives considered
- Single DB with multiple schemas → simpler joins but couples services
- Event-sourced storage → powerful but heavy for MVP

## Follow-ups
- Establish backup/restore per DB; document DR runbook
