# ADR-006: Error envelope & API/event versioning
Date: 2025-09-01
Status: Accepted

## Context
We need predictable error responses across services and a plan to evolve contracts safely.

## Decision
**Error Envelope**
```json
{
  "error": {
    "code": "string_like.PAYROLL_PERIOD_LOCKED",
    "message": "Human readable message",
    "details": [{"field": "periodId", "issue": "locked"}],
    "traceId": "uuid"
  }
}
