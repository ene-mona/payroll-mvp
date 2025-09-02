# ADR-004: Interservice communication — REST + Outbox for reliability
Date: 2025-09-01
Status: Accepted

## Context
As a solo dev, we need simple comms with reliability for payments without standing up Kafka/Rabbit immediately.

## Decision
- **Primary**: synchronous **REST** between services for reads and admin flows
- **Async reliability**: adopt the **Outbox** pattern for payment-related publishes
    - Writer stores a domain event in an outbox table **atomically** with state change
    - A background worker forwards to the consumer (HTTP) with retries & backoff
    - Webhooks from Remita are treated idempotently and can also enqueue events
- **Idempotency**: use `Idempotency-Key` on write endpoints; dedupe in DB
- **Tracing**: propagate `traceId` header across calls

## Consequences
**Positive**
- Very low ops overhead (no broker to run)
- Still get at-least-once semantics for payment flows
- Easy to replace HTTP forwarding with a broker later

**Negative**
- Custom outbox worker adds code to maintain
- No true pub/sub fan-out (acceptable for MVP)

## Follow-ups
- If fan-out needs grow, introduce a broker (Kafka/Rabbit) and switch outbox transport
