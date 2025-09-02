# Bounded Contexts & Ownership

## org-service
- **Owns**: Organization(UUID), Department(UUID)
- **Does not**: store employees or payroll data.
- **Exposes**: Admin CRUD; other services use org/department IDs only.

## employee-service
- **Owns**: Employee(UUID), employment terms, bank info, `keycloakUserId`
- **Does not**: compute payroll or payments.
- **Exposes**: Admin/HR CRUD; `GET /me` for employees (ESS).

## payroll-service
- **Owns**: PayrollCalendar, PayrollPeriod (OPEN/CLOSED/LOCKED), SalaryStructure, TaxTable, Payslip, PayrollRun
- **Does not**: call Remita directly.
- **Exposes**: Configure tax/allowances, open/close periods, run payroll, get payslips.
- **Emits**: `PayrollPaymentRequested`

## payment-service
- **Owns**: PaymentBatch, PaymentInstruction, RemittanceInstruction, PaymentEvent, Outbox
- **Does not**: expose end-user mutation endpoints.
- **Exposes**: Admin read/status; Remita webhooks; reconciliation.
- **Emits**: `PaymentStatusUpdated`

## reporting-service
- **Owns**: Read models/materialized views built from APIs/events.
- **Does not**: update source domains.
- **Exposes**: Aggregated reports and statutory exports.

## gateway
- **Owns**: none.
- **Does**: OIDC login, route to `/api/*`, add cross-cutting headers, error mapping.
