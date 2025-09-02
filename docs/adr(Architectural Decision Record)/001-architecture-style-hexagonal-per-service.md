# ADR-001: Architecture style — hexagonal per service
Date: 2025-09-01
Status: Accepted

## Context
We’re building a microservices MVP (gateway + 5 services) solo. We need a structure that:
- Keeps domain logic independent of frameworks
- Makes integrations (DB, HTTP, Keycloak) replaceable
- Enables testable units without booting the whole app

## Decision
Use **Hexagonal (Ports & Adapters)** in every Spring Boot service:
- **Domain/Core**: entities, value objects, services, use-cases
- **Inbound ports/adapters**: REST controllers (Spring MVC)
- **Outbound ports/adapters**: repositories (JPA), HTTP clients (WebClient), PDF/exporters, Remita client
- **Configuration**: wiring, security, mappers (MapStruct), validation
- Shared cross-cutting util in a small `platform-common` lib (logging filter, error model, money utils).

## Consequences
**Positive**
- Domain logic is clean, testable, and framework-lite
- Integrations can be swapped without touching core logic
- Clear seams for contract-first dev (OpenAPI)

**Negative**
- Slight upfront overhead (layers, interfaces)
- More packages/modules to keep tidy

## Follow-ups
- Provide a sample package layout in each service
- Enforce module boundaries in code review
