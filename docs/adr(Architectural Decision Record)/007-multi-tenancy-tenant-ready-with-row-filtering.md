# ADR-007: Multi-tenancy — tenant-ready with row filtering
Date: 2025-09-01
Status: Accepted

## Context
We may serve multiple companies later, but MVP must ship fast.

## Decision
- Use **shared DB with `tenant_id` column** in every table per service.
- Enforce tenant at application level now; optional **Postgres RLS** can be enabled later.
- Gateway passes `X-Tenant-Id` from a Keycloak `tenantId` claim.
- Payment credentials and tax tables are stored per tenant.

## Consequences
+ Quick to implement; minimal ops overhead
+ Easy to evolve to schema-per-tenant or DB-per-tenant later
- Must be disciplined about always scoping queries by tenant
- RLS recommended before production with multiple tenants

## Follow-ups
- Add tenant claim mapper in Keycloak and gateway header propagation
- Add unique indexes including `tenant_id`
- Add tests: cross-tenant access must fail
