# HFX Connect

A Halifax community-services directory with map and nearby search, open-now hours, community contributions and moderated verification, built on Spring Boot, PostGIS and Next.js.

[![CI](https://github.com/beaprogram/hfx-connect/actions/workflows/ci.yml/badge.svg)](https://github.com/beaprogram/hfx-connect/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/github/license/beaprogram/hfx-connect)](LICENSE)
[![Top language](https://img.shields.io/github/languages/top/beaprogram/hfx-connect)](https://github.com/beaprogram/hfx-connect)

## Live demo

Not deployed yet. The full stack runs locally with the steps in [Quick start](#quick-start).

## What it does

- **Find services.** Keyword search, category, cost, verification and open-now filters, sorting and pagination, all enforced server-side. A map view uses browser geolocation, marker clustering and a PostGIS radius search, and each detail page shows the weekly schedule and whether the service is open now in Halifax time.
- **Contribute.** Registered users save resources, propose new listings and report incorrect information, then track or withdraw what they submitted.
- **Moderate and verify.** Moderators review both contribution types, publish approved listings and apply corrections with an audit trail. Organizations create profiles, administrators verify them, and a verified organization can claim ownership of an existing listing.

## Key results

| Result | Measured | Source |
|---|---|---|
| Automated tests | 1,300 passing in CI: 757 backend tests (JUnit, Mockito, Testcontainers on PostgreSQL with PostGIS) and 543 frontend Jest tests in 70 suites | [CI workflow](.github/workflows/ci.yml) |
| Test isolation | The backend suite passes in both default and reverse-alphabetical class order against one shared database | [CategoryApiIntegrationTest.java](backend/src/test/java/com/hfxconnect/category/CategoryApiIntegrationTest.java) |
| API surface | 57 REST endpoints across 15 controllers under `/api/v1`, documented with OpenAPI | [API documentation](docs/api/README.md) |
| Design record | 17 architecture decision records and 11 versioned Flyway migrations | [docs/decisions](docs/decisions/), [migrations](backend/src/main/resources/db/migration) |

## Architecture

```mermaid
flowchart LR
    U[Browser] --> FE["Next.js frontend<br/>React, TanStack Query, Zod"]
    FE -- "REST /api/v1<br/>Bearer access token" --> API
    FE -. "HttpOnly refresh cookie" .-> API
    FE --> TILES["OpenStreetMap tiles<br/>Leaflet map"]

    subgraph API["Spring Boot API (Spring Security, JWT)"]
        AUTH["Auth: login, refresh rotation<br/>with reuse detection, roles"]
        RES["Resources: keyword search, filters,<br/>open now, nearby search"]
        CONTRIB["Saved resources, submissions,<br/>correction reports"]
        MOD["Moderation queue<br/>and audit events"]
        ORG["Organizations, verification,<br/>ownership claims"]
    end

    API --> DB[("PostgreSQL 17 + PostGIS<br/>Flyway migrations")]
```

- **Nearby search** runs `ST_DWithin` over a `geography` column with a GIST index ([ADR-012](docs/decisions/ADR-012-postgis-nearby-search-design.md)).
- **Sessions** use a short-lived access token held in memory and a rotating refresh token in an `HttpOnly` cookie; a reused refresh token is rejected ([ADR-008](docs/decisions/ADR-008-authentication-session-architecture.md)).
- **Authorization** is enforced by the backend's security configuration on every request. Organization ownership adds object-level checks on `/api/v1/organizations/me/**` ([ADR-009](docs/decisions/ADR-009-request-authentication-and-role-authorization.md), [ADR-017](docs/decisions/ADR-017-organization-identity-and-ownership.md)).
- **Moderation decisions** take a row lock before checking status, so two moderators cannot decide the same submission or report. Approving a correction also locks the listing it changes, because two reports can target the same one. The trade-off is that the second reviewer waits briefly instead of failing at commit ([ADR-016](docs/decisions/ADR-016-moderation-workflow-design.md), [concurrency tests](backend/src/test/java/com/hfxconnect/moderation/ModerationConcurrencyIntegrationTest.java)).

More detail: [system overview](docs/architecture/system-overview.md), [backend](docs/architecture/backend-architecture.md), [frontend](docs/architecture/frontend-architecture.md) and [security](docs/architecture/security-architecture.md) architecture.

## Quick start

Requires Docker, JDK 21 and Node.js 20 or later. Compose runs the database; the backend and frontend run from source.

```bash
docker compose up -d                       # PostgreSQL 17 + PostGIS on :5432

cd backend
cp .env.example .env                       # development-only JWT_SECRET placeholder
set -a; source .env; set +a
./mvnw spring-boot:run                     # API on :8080, Flyway migrates on startup

cd ../frontend
npm install
npm run dev                                # http://localhost:3000
```

The API contract is live at http://localhost:8080/swagger-ui.html. `docker compose down -v` deletes the local database volume; `docker compose down` keeps it.

## Tests

```bash
cd backend && ./mvnw verify                # 757 tests, needs Docker for Testcontainers
cd frontend && npm ci && npm run lint && npm run typecheck && npm test && npm run build
```

Current verified count: **1,300 tests** (757 backend, 543 frontend), passing in [CI](.github/workflows/ci.yml) on every push and pull request.

## Tech stack

| Layer | Technology |
|---|---|
| Frontend | Next.js, React, TypeScript, Tailwind CSS, TanStack Query, Zod, Leaflet |
| Backend | Java 21, Spring Boot, Spring Security, JJWT, Spring Data JPA, Maven |
| Database | PostgreSQL 17 with PostGIS, Flyway |
| Testing | JUnit, Mockito, Testcontainers, Jest, React Testing Library |
| Delivery | Docker Compose, GitHub Actions |

## Project structure

```
backend/                 Spring Boot API, Flyway migrations, tests
frontend/                Next.js application and tests
docs/
  product/               Problem, personas, MVP scope, user stories
  architecture/          System, backend, frontend and security architecture
  decisions/             17 architecture decision records
  api/                   API documentation
  database/              Schema documentation
  milestones/            Scope and completion summary for each milestone
docker-compose.yml       Local PostgreSQL with PostGIS
```

## Limitations

- **Small rate limits and no access-token revocation.** Sign-in is limited to 10 attempts per email in 15 minutes, and registration and contributions have hourly limits. They are kept in memory for one instance, and other routes have none. A compromised access token stays valid until it expires (15 minutes by default). See the [security architecture](docs/architecture/security-architecture.md).
- **No email delivery.** New accounts are never email-verified, and there is no password reset, MFA or social login.
- **No update or delete endpoints** on the category and resource APIs, and no public UI for creating categories or entering a resource's location.
- **Simple search.** Keyword search is a case-insensitive substring match with no ranking or typo tolerance ([ADR-010](docs/decisions/ADR-010-keyword-search-design.md)). Distance is straight-line, with no geocoding or routing.
- **One interval per day** for operating hours, fixed to `America/Halifax` ([ADR-011](docs/decisions/ADR-011-operating-hours-and-open-now.md)).
- **No notifications, reviewer assignment, bulk review, appeals, multi-member organizations or events** on top of the contribution, moderation and organization workflows.
- **Map tiles** come from the public OpenStreetMap tile server, with no production tile provider.
- **Not deployed.** Invented sample listings and a free hosting setup are ready ([deployment](docs/deployment.md)).

## Documentation

- [Problem, vision and success criteria](docs/product/problem-and-vision.md)
- [MVP scope](docs/product/mvp-scope.md) and [user stories](docs/product/user-journeys-and-stories.md)
- [Architecture decision records](docs/decisions/)
- [API documentation](docs/api/README.md) and [database documentation](docs/database/)
- [Development workflow](docs/development-workflow.md) and [milestones](docs/milestones/)
- [Backend README](backend/README.md) and [frontend README](frontend/README.md)

Licensed under [MIT](LICENSE).
