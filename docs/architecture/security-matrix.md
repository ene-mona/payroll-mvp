# Security & Auth Matrix (Keycloak)

**Realm:** payroll-proc

## Clients
- **ui-gateway** (public, PKCE) — browser-based Admin/ESS
- **gateway-service** (confidential) — back-channel if needed
- **org-service**, **employee-service**, **payroll-service**, **payment-service**, **reporting-service** (confidential) — client-credentials for S2S

## Realm Roles
- **ADMIN**, **HR_MANAGER**, **FINANCE**, **EMPLOYEE**  
  Token carries `roles` claim mapped from realm roles (protocol mapper).

## Endpoint → Role Examples
- **org-service**: CRUD → `ADMIN`
- **employee-service**: CRUD → `ADMIN`/`HR_MANAGER`; `GET /me` → `EMPLOYEE` (self)
- **payroll-service**: run/close/lock periods → `HR_MANAGER`; tax table edits → `ADMIN`; `GET payslip` → `EMPLOYEE` (self) / `HR_MANAGER`
- **payment-service**: admin status → `FINANCE`/`ADMIN`; webhooks (no auth, signature verified)
- **reporting-service**: reports/exports → `FINANCE`/`ADMIN`

## S2S (service-to-service)
- Use **client-credentials** tokens from per-service confidential clients.
- Keep scopes/roles minimal; short token TTL; cache tokens on callers.

---

## Tenant propagation (multi-tenancy)

**Goal:** every request is scoped to exactly one tenant.

### Keycloak → token
- Add a **user attribute** `tenantId` for each user.
- Add a **Protocol Mapper** (User Attribute → Token Claim):
  - *Name:* `tenantId`
  - *Token Claim Name:* `tenantId`
  - *Add to access token:* ✅
  - *JSON type:* String

### Gateway → downstream
- After OIDC verification at the gateway, **extract `tenantId` from the JWT**.
- **Add header `X-Tenant-Id: <uuid>`** to every proxied request.
- **Never trust inbound** `X-Tenant-Id` from the browser; remove any existing header before adding your own.
- **Reject** requests if the token has no `tenantId` (400/401).

> Minimal idea for Gateway filters:
> - RemoveRequestHeader=`X-Tenant-Id`
> - Custom filter `JwtTenant` that reads `tenantId` from JWT and adds `X-Tenant-Id`.

### Services (receivers)
- Require header **`X-Tenant-Id`** on every request.
- A small servlet filter stores it into a **`TenantContext`** (ThreadLocal) for the request.
- All repositories/queries must include `tenant_id = TenantContext.id`.
- (Optional, stronger) at transaction start set:
