# Event Catalog

Event: PayrollPaymentRequested
Producer: payroll-service
Consumers: payment-service
Payload:
{
"eventId": "uuid",
"occurredAt": "iso-8601",
"periodId": "uuid",
"organizationId": "uuid",
"items": [
{ "employeeId": "uuid", "amount": 250000, "accountNumber": "0123456789", "bankCode": "058", "narration": "Salary Aug 2025" }
],
"traceId": "uuid"
}
Idempotency: eventId unique; consumer must be idempotent.

Event: PaymentStatusUpdated
Producer: payment-service (from Remita callbacks/reconciliation)
Consumers: payroll-service, reporting-service
Payload:
{
"eventId": "uuid",
"paymentInstructionId": "uuid",
"batchId": "uuid",
"employeeId": "uuid",
"status": "PENDING|SUCCESS|FAILED",
"providerRef": "string",
"failureReason": "string|null",
"occurredAt": "iso-8601",
"traceId": "uuid"
}
