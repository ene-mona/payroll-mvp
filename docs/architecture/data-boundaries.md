# Data Boundaries & Schemas

General rules:
- Foreign keys exist **only within a service DB**. Cross-service references are UUIDs with “external reference” notes.
- No shared database. Each service has its own Postgres.
- Standard ID fields: `id UUID` (pk), `created_at`, `updated_at`.

Examples:

## Multi-tenancy additions

- Every business table includes **tenant_id UUID NOT NULL**.
- All queries (read/write) are **scoped by tenant_id**.
- All **unique constraints include tenant_id** (so tenants can use the same codes/names without clashes).
- Add an **index on tenant_id** for each table (and composite indexes where useful).
- Cross-service references remain **opaque UUIDs**; never create cross-DB FKs.
- (Optional, before real multi-tenant prod) enable **Postgres Row-Level Security (RLS)** and set `app.tenant_id` per request.

### Example schema updates

**employee-service**
- `employee(tenant_id uuid not null, id uuid pk, organization_id uuid ext, keycloak_user_id uuid, first_name, last_name, bank_account, bank_code, ..., created_at, updated_at)`
    - Index: `(tenant_id)`
    - Example unique: `uq_employee_email_tenant(tenant_id, email)`
- `employment_terms(tenant_id uuid not null, employee_id fk, grade, level, salary_base, ...)`
    - Index: `(tenant_id)`

**payroll-service**
- `payroll_calendar(tenant_id uuid not null, id, name, frequency)`
    - Unique: `uq_calendar_name_tenant(tenant_id, name)`
- `payroll_period(tenant_id uuid not null, id, calendar_id fk, month, year, status enum[OPEN,CLOSED,LOCKED])`
    - Unique: `uq_period(tenant_id, calendar_id, month, year)`
- `salary_structure(tenant_id uuid not null, employee_id uuid ext, components jsonb)`
- `payslip(tenant_id uuid not null, id, employee_id uuid ext, period_id fk, gross, paye, pension, nhf, net, breakdown jsonb)`

**payment-service**
- `payment_batch(tenant_id uuid not null, id, period_id uuid ext, status, requested_at)`
- `payment_instruction(tenant_id uuid not null, id, batch_id fk, employee_id uuid ext, amount, bank_code, account_number, status, remita_ref, last_error)`
- `outbox(tenant_id uuid not null, id, type, payload jsonb, status, next_attempt_at, attempts, last_error)`
- `payment_provider_config(tenant_id uuid not null, provider text, credentials_json jsonb, active boolean)`
    - Unique: `uq_provider_config(tenant_id, provider)`
