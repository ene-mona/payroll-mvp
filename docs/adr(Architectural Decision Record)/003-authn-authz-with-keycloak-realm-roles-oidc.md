# ADR-003: AuthN/AuthZ with Keycloak (realm roles + OIDC)
Date: 2025-09-01
Status: Accepted

## Context
We need SSO for Admin/ESS and consistent security across services with minimal custom auth code.

## Decision
- **IdP**: Keycloak, realm: `payroll-proc`
- **Browser login**: OIDC Authorization Code + PKCE via `ui-gateway` client
- **Services**: Spring Security OAuth2 **resource servers** validating JWT from Keycloak
- **Roles** (realm roles): `ADMIN`, `HR_MANAGER`, `FINANCE`, `EMPLOYEE` mapped into a `roles` claim
- **S2S**: client-credentials flow using per-service confidential clients
- **Gateway**: performs frontend login and forwards JWT to services; services still validate tokens independently

## Consequences
**Positive**
- Centralized identity/roles; minimal custom security code
- Works for both browser users and service-to-service calls
- Easy to add MFA/TOTP later (Keycloak feature)

**Negative**
- Requires running Keycloak in dev (compose)
- Token configuration & CORS must be tuned carefully

## Follow-ups
- Realm export JSON with clients/roles for repeatable bootstrap
- Add token lifetimes, password policy, and (optional) MFA in a later iteration
