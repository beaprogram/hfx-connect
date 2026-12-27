# Security Architecture

> Status: written once Milestone 5B gave the project its first real
> authentication session; updated in Milestone 5C, which added request-level
> authentication, role-based authorization, and the first protected frontend
> routes. Describes the security posture of the backend and frontend as they
> actually exist today — not a target state.

## What Exists Today

| Capability | Status |
|---|---|
| Password hashing | BCrypt, strength 12 (Milestone 5A — [ADR-007](../decisions/ADR-007-user-identity-and-password-hashing.md)) |
| Registration | `POST /api/v1/auth/register` — creates a `USER`/`ACTIVE`/unverified account only; privilege escalation structurally impossible (Milestone 5A) |
| Login | `POST /api/v1/auth/login` — generic failure response, timing-mitigated (Milestone 5B — [ADR-008](../decisions/ADR-008-authentication-session-architecture.md)) |
| Access tokens | Short-lived (15 min default) signed JWT (HS256), issued by `AccessTokenService`, **now validated on every protected request** (Milestone 5C) |
| Refresh sessions | Opaque, SHA-256-hashed, rotating, reuse-detected, revocable (Milestone 5B) |
| Logout | Revokes the matching refresh session; idempotent |
| CORS | Explicit origin allowlist, credentials enabled only for it, `Authorization` header allowed (Milestone 5C), no wildcard |
| Request-level authentication | `com.hfxconnect.security.JwtAuthenticationFilter` + `SecurityConfig` (Milestone 5C) — see below |
| Role-based authorization | `SecurityConfig`'s route matrix (Milestone 5C) — see below |
| Rate limiting | In memory, per instance: login per email, registration, contributions. No other route |
| Access-token revocation | **None** — a compromised access token is valid until it naturally expires |
| Frontend session | In-memory access token only, refresh-cookie-based restoration (Milestone 5C) — see below |

## Authentication Model

A registered user obtains a session by logging in (or refreshing an existing
session). A session consists of two independently-transported tokens with
deliberately different lifetimes, storage, and threat models:

- **Access token** — a signed JWT, returned in the JSON response body,
  presented as `Authorization: Bearer <token>` on every authenticated
  request. Short-lived (15 minutes by default) so a leaked copy has a small
  exposure window. Never placed in a cookie.
- **Refresh token** — a 256-bit random value, set only as an `HttpOnly`
  cookie (`hfx_refresh_token`), never returned in JSON, never readable by
  JavaScript. Long-lived (30 days by default) but rotated on every use and
  revocable server-side.

See [ADR-008](../decisions/ADR-008-authentication-session-architecture.md)
for the token design, and
[ADR-009](../decisions/ADR-009-request-authentication-and-role-authorization.md)
for how a presented access token is turned into an authorization decision
(Milestone 5C).

## Request Authentication (Milestone 5C)

Every request passes through `com.hfxconnect.security.JwtAuthenticationFilter`
(a `OncePerRequestFilter`, wired into `SecurityConfig`'s `SecurityFilterChain`
ahead of `UsernamePasswordAuthenticationFilter`) before reaching a controller:

1. If no `Authorization: Bearer <token>` header is present, the request
   continues unauthenticated — whether that's acceptable is entirely
   `SecurityConfig`'s route-matcher decision, not this filter's.
2. If present, the token is validated via the existing
   `AccessTokenService.validate` (signature, expiration, issuer — unchanged
   since Milestone 5B). An invalid token (bad signature, expired, wrong
   issuer, malformed) also leaves the request unauthenticated.
3. **The account is re-loaded from the database by the token's `sub`, and
   its *current* `status` and `role` are used — never the JWT's own `role`
   claim.** A suspended/deactivated account, or one that no longer exists,
   is rejected even with a technically-valid, unexpired signature. This is
   the single most important authorization decision this milestone makes;
   see ADR-009's "Current-Request Identity" section for the full reasoning,
   and `AuthorizationMatrixApiIntegrationTest` for the live-database proof
   (issuing a token as `USER`, promoting the account to `ADMIN` afterward,
   and confirming the *same, unchanged* token now authorizes an `ADMIN`
   action).
4. Only `ACTIVE` accounts authenticate — `SUSPENDED` and `DEACTIVATED` do
   not. `PENDING_VERIFICATION` is currently unreachable (registration has
   only ever created `ACTIVE` accounts since Milestone 5A) but is rejected
   too, for completeness.
5. A missing token on a protected route, an invalid token, or a
   non-`ACTIVE` account all produce the identical `401
   AUTHENTICATION_REQUIRED` response — deliberately indistinguishable, for
   the same information-hiding reason login's generic failure already is
   (revealing "this account exists but is suspended" to an anonymous caller
   would confirm the account's existence and state).

The filter never performs authorization (role checks) itself and never
queries refresh sessions — both would blur a boundary `SecurityConfig`/
`RefreshSessionService` already own cleanly.

## Role-Based Authorization (Milestone 5C)

`SecurityConfig`'s `authorizeHttpRequests` is the single place the route
matrix is expressed:

| Route | Requirement |
|---|---|
| `POST /api/v1/auth/{register,login,refresh,logout}` | Public |
| `GET /api/v1/categories`, `/api/v1/categories/**` | Public |
| `GET /api/v1/resources`, `/api/v1/resources/**` | Public |
| `GET /actuator/health` | Public |
| `/v3/api-docs/**`, `/swagger-ui/**`, `/swagger-ui.html` | Public (local/dev tooling) |
| `GET /api/v1/users/me` | Any authenticated, `ACTIVE` account |
| `POST /api/v1/categories` | `ADMIN` only |
| `POST /api/v1/resources` | `ADMIN` or `MODERATOR` |
| `PUT /api/v1/resources/{id}/operating-hours` | `ADMIN` or `MODERATOR` (Milestone 6B) |
| `PUT /api/v1/resources/{id}/location` | `ADMIN` or `MODERATOR` (Milestone 7A) |
| `/api/v1/moderation/**` | `ADMIN` or `MODERATOR` (Milestone 9A) — one matcher covers all eleven moderation routes (queue, detail, approve, reject, audit history, for both contribution domains) |
| `/api/v1/organizations/me`, `/api/v1/organizations/me/**` | `ORGANIZATION` only (Milestone 10A) — declared before the public slug matcher below, so first-match-wins protects it |
| `GET /api/v1/organizations/{slug}` | Public (Milestone 10A) — only a single path segment, so `/me` is never reachable through this matcher |
| `/api/v1/admin/organizations/**` | `ADMIN` only (Milestone 10A) — deliberately not extended to `MODERATOR`, unlike `/api/v1/moderation/**` |
| `/api/v1/admin/resource-ownership-claims/**` | `ADMIN` only (Milestone 10A) |
| Everything else | `authenticated()` — fail closed by default (this is what covers the current-user resource-submission/correction-report routes, Milestone 8B — any authenticated role) |

`ORGANIZATION` accounts still cannot create or directly edit a resource
— `POST /api/v1/resources` remains `ADMIN`/`MODERATOR` only. Milestone
10A gives a verified organization a narrower, different capability:
requesting ownership of an *existing* resource through the
ownership-claim workflow (`ADMIN`-approved, never automatic) — not
resource authorship. Direct organization-managed resource creation/
editing remains out of scope; see ADR-017's "Out of Scope" and the
milestone doc's Known Limitations.

Roles map to Spring Security authorities as `ROLE_USER`/`ROLE_ORGANIZATION`/
`ROLE_MODERATOR`/`ROLE_ADMIN`. No role hierarchy is configured — this
milestone's entire policy is two explicit rules, which a hierarchy would
only obscure. Request matchers were chosen over `@PreAuthorize` +
`@EnableMethodSecurity` specifically because every rule here is expressible
as "this method+path needs this role," with no per-object/ownership logic
yet — see ADR-009 for the full alternatives-considered discussion.

An authenticated caller whose role doesn't authorize an action receives
`403 ACCESS_DENIED` with a generic message ("You do not have permission to
perform this action.") — never the specific authorization expression or
role that was required.

## Custom Entry Point and Access-Denied Handler

Spring Security's own default 401/403 responses are plain HTML/text, not
this project's `ApiError` shape. `com.hfxconnect.security.
ApiAuthenticationEntryPoint`/`ApiAccessDeniedHandler` write the standard
shape directly — they run outside `DispatcherServlet`, so
`GlobalExceptionHandler` is never in the call path for either. Neither ever
includes a stack trace, JWT parser detail, token contents, signing-key
information, or internal class names.

## Cookie Policy

| Attribute | Value | Rationale |
|---|---|---|
| Name | `hfx_refresh_token` | |
| `HttpOnly` | always `true` | Never readable by JavaScript — the entire point of using a cookie over returning it in JSON |
| `Path` | `/api/v1/auth` | Scoped to the endpoints that actually need it, not sent on every API request |
| `Max-Age` | matches `JWT_REFRESH_TOKEN_TTL` | The cookie should never outlive the session it carries |
| `Secure` | `AUTH_COOKIE_SECURE` (env-configured; `false` for local dev) | Local dev is plain HTTP; browsers reject `Secure` cookies over HTTP entirely |
| `SameSite` | `AUTH_COOKIE_SAME_SITE` (env-configured; `Lax` for local dev) | Local dev (`localhost:3000`/`:8080`) is cross-origin but same-*site*, where `Lax` still works; production (Vercel/Render — genuinely cross-site) needs `None`+`Secure=true` |

**Production deployment must explicitly set** `AUTH_COOKIE_SECURE=true` and
`AUTH_COOKIE_SAME_SITE=None` — the local-dev defaults are wrong for the real
topology. See `.env.example` and `backend/README.md`.

## CORS

`WebCorsConfig` now exposes a `CorsConfigurationSource` bean (previously a
`WebMvcConfigurer.addCorsMappings` implementation), because Spring
Security's `HttpSecurity.cors()` needs exactly that bean to delegate to and
does not read `WebMvcConfigurer` registrations — one CORS policy
definition, referenced from the one place (`SecurityConfig`) that now
enforces it for every request. `/api/v1/**` allows requests only from the
explicit, environment-configured origin allowlist (`CORS_ALLOWED_ORIGINS`)
— never a `"*"` wildcard. `allowedHeaders` now includes `Authorization`
(Milestone 5C), required for the browser to send the Bearer access token
cross-origin at all. `allowCredentials` remains `true` (Milestone 5B), which
stays legal only because the origin allowlist has no wildcard.
`allowedMethods` now includes `PUT` and `DELETE` (Milestone 8A) — a gap
that had existed since this bean was first introduced (only `GET`/`POST`
were ever listed), invisible until Milestone 8A's saved-resources
save/remove endpoints became the first browser-driven routes to actually
need them; found during that milestone's own manual browser verification
(a real CORS preflight failure, not caught by any backend integration
test, since those call the API directly rather than through a browser's
CORS layer) and fixed with a regression test
(`CorsConfigurationIntegrationTest`).

## CSRF

Spring Security's CSRF protection defends session-*cookie*-authenticated
state-changing requests against a forged cross-site request — this
project's protected routes authenticate via the `Authorization` header,
which a cross-site page cannot set on a request it forges (unlike a cookie).
The standard CSRF threat model doesn't apply to them, so CSRF protection is
disabled for the API (`csrf(AbstractHttpConfigurer::disable)`), consistent
with stateless-JWT-API reference configurations.

The refresh/logout endpoints are the one place a real cookie is involved,
and were reviewed specifically: both are `POST`-only, `SameSite`-scoped, and
the CORS allowlist means no unconfigured origin can complete a credentialed
cross-origin request that would receive the response. A narrow residual (a
bare cross-site form `POST` reaching `/refresh` under `SameSite=Lax`,
unable to read the response or authenticate as the victim) is accepted, not
eliminated — see [ADR-009](../decisions/ADR-009-request-authentication-and-role-authorization.md)'s
"CSRF Review" for the full analysis.

## Account Status Enforcement

Login, refresh, and now every authenticated request check the owning
account's `status` (`com.hfxconnect.user.AccountStatus`): only `ACTIVE`
accounts may authenticate, refresh, or make an authenticated request. Login/
refresh against a non-`ACTIVE` account return `403 ACCOUNT_UNAVAILABLE`
(credentials/token were valid, but the account can't hold a session); a
request-level authentication failure (missing token, invalid token, or
non-`ACTIVE` account on an already-issued token) returns `401
AUTHENTICATION_REQUIRED` instead — see "Request Authentication" above for
why these are deliberately the same response regardless of the specific
reason.

## Frontend Session Architecture (Milestone 5C)

- The access token lives only in an in-memory React context
  (`lib/auth/auth-provider.tsx`) — never `localStorage`, `sessionStorage`,
  or a cookie set from JavaScript.
- Session restoration on page load calls `POST /api/v1/auth/refresh` with
  `credentials: "include"`, exchanging the `HttpOnly` cookie (which this
  frontend's own code can never read) for a fresh access token. Failure is
  an ordinary signed-out outcome, not an error.
- Concurrent refresh attempts are coalesced into a single in-flight request
  (single-flight), because refresh-token rotation means two simultaneous
  refreshes could trigger a false-positive family-wide revocation.
- `/dashboard` is guarded by a client-side component
  (`components/auth/protected-route.tsx`), not Next.js middleware/Proxy —
  this project's direct-frontend-to-backend architecture
  ([ADR-006](../decisions/ADR-006-frontend-backend-connectivity.md)) means
  the refresh cookie belongs to the backend's own origin, which a Next.js
  server-side check could never validate anyway. **This guard is a UX
  convenience only; the backend's `SecurityConfig` is the actual security
  boundary**, regardless of what the frontend renders or hides.

Full design: [ADR-009](../decisions/ADR-009-request-authentication-and-role-authorization.md).

## Error Responses

Authentication failures never reveal whether a specific email is
registered: unknown email and wrong password return the exact same `401
AUTHENTICATION_FAILED` body. Refresh-token failures
(`INVALID_REFRESH_TOKEN`, `REFRESH_TOKEN_EXPIRED`, `REFRESH_TOKEN_REUSED`,
`AUTHENTICATION_REQUIRED`) remain distinguishable from each other — a
refresh token is a high-entropy secret only its legitimate holder could
present, a different category of information than login-email enumeration.
Request-authentication failures (missing/invalid token, disabled account)
are collapsed into one `401 AUTHENTICATION_REQUIRED`, and authorization
failures (wrong role) into one `403 ACCESS_DENIED` — see "Request
Authentication" and "Role-Based Authorization" above. See
`docs/api/README.md` for the full error-shape/status-code reference.

## Honest Limitations

- **Small rate limits.** Login, registration and contributions are limited in memory for one instance (`RateLimits`).
  A shared limiter is deferred, as
  before, to a later security/deployment milestone.
- **No access-token revocation.** A compromised access token is valid until
  it naturally expires (≤15 minutes), independent of any account role/status
  change — the per-request database reload (Milestone 5C) catches a
  suspended/demoted account on its *next* request, but cannot invalidate an
  already-issued, not-yet-expired token immediately.
- **The CSRF residual described above is accepted, not eliminated.**
- **No object-level/ownership authorization exists.** Every 5C rule is
  role-based; "this resource belongs to this organization" isn't a concept
  yet (Milestone 10).
- **No automated dependency-vulnerability scanning is configured** in this
  project.
- **A narrow, accepted concurrency edge case** (unchanged from ADR-008): two
  genuinely simultaneous legitimate refresh requests presenting the same
  token can trigger a false-positive family-wide revocation.

## Geospatial Search and the Map (Milestone 7A/7B)

`GET /api/v1/resources/nearby` (Milestone 7A) and the interactive map
built on top of it (Milestone 7B) intentionally sit outside the
authentication model above:

- Nearby search is public, exactly like the plain resource list — no
  token, no session, no role check. Only `PUT /resources/{id}/location`
  (writing a resource's coordinate) requires an `ADMIN`/`MODERATOR`
  access token, unchanged from every other resource-mutation endpoint.
- Browser geolocation (Milestone 7B) is a frontend-only, client-side
  browser permission — it has no relationship to this project's
  authentication session at all. A caller's geolocated coordinate is
  never sent to any endpoint that requires authentication, never
  attached to a user account, and never persisted anywhere (see
  [ADR-013](../decisions/ADR-013-interactive-map-and-geolocation-design.md)'s
  "Location Privacy" section for the full accounting, including the
  honest caveat that the coordinate is still visible in the request URL
  itself, the same inherent property any `GET` query parameter has).
- The map's `ViewToggle`/List-Map presentation switch is UI state only —
  it is not, and is not described anywhere as, an authorization boundary.
  The backend's existing role checks remain the sole authority for every
  protected operation.

## Saved Resources and Private-Account-Data Isolation (Milestone 8A)

Saved resources are this project's first genuinely private, per-account
data beyond authentication itself, and were reviewed accordingly:

- Every saved-resource endpoint requires a Bearer access token for an
  `ACTIVE`-status account; the user id is always taken from
  `CurrentUserPrincipal` (the validated token), never from a path,
  query, or body parameter — there is no way for one account to read or
  modify another account's saved resources through any parameter
  manipulation.
- Saved-resource data is never written to `localStorage` or
  `sessionStorage`, and never appears in any public/unauthenticated API
  response — confirmed by dedicated tests and by direct browser-storage
  inspection during manual verification.
- The frontend's `QueryClient` cache — which, unlike the backend, is
  shared browser-side state that could in principle outlive one
  account's session — is explicitly cleared of every saved-resource
  query on logout and on detecting an account switch within the same
  browser tab, preventing a second user's session from momentarily
  showing the first user's cached saved state. See
  [ADR-014](../decisions/ADR-014-saved-resources-design.md) and
  "Saved Resources and Private-Data Cache Isolation" in the frontend
  architecture doc.
- The signed-out "Sign in to save" link's `returnTo` parameter is
  validated against absolute-URL, protocol-relative-URL, and
  non-relative-path input before ever being used in a redirect
  (`isSafeReturnPath`) — an unvalidated return path here would otherwise
  be a straightforward open-redirect vector attached to the login flow.
- A genuine, pre-existing CORS gap (missing `PUT`/`DELETE` in
  `allowedMethods`) was found and fixed during this milestone — see
  "CORS" above.

## Community Contributions and Ownership Isolation (Milestone 8B)

Resource submissions and correction reports extend the exact isolation
model above to a second and third private-data domain, with no new
security mechanism invented:

- Every endpoint requires a Bearer access token for an `ACTIVE`-status
  account; the owner id is always `CurrentUserPrincipal`, never a
  client-supplied value — confirmed directly (`git grep userId` across
  both new packages shows every call site is `principal.userId()`).
- A request for another account's submission or report — list, detail,
  or withdraw — returns the identical `404` a genuinely nonexistent id
  would; no response anywhere distinguishes "doesn't exist" from
  "exists but isn't yours."
- No moderator, approval, or rejection endpoint exists in this
  milestone at all — confirmed by direct inspection of every mapped
  route in `ResourceSubmissionController`/`CorrectionReportController`.
  `APPROVED`/`REJECTED` exist only as schema/enum values with no code
  path that assigns them.
- `ProtectedRoute`'s redirect (now covering `/submit-resource` and
  `/resources/[slug]/report`) reuses Milestone 8A's already-tested
  `isSafeReturnPath`/`buildLoginHref` unchanged — no new redirect-
  validation logic was written, so no new open-redirect surface was
  introduced by extending the guard to more routes.
- Both duplicate-pending database constraints were verified to resolve
  a genuine concurrent-request race to `409`, never a `500` or a
  duplicate row — the same "database constraint is the authority, not
  the application check alone" posture ADR-014 already established.

## Moderation Authorization and Concurrency (Milestone 9A)

Full design: [ADR-016](../decisions/ADR-016-moderation-workflow-design.md).

- `/api/v1/moderation/**` requires `ADMIN`/`MODERATOR`, backed by the
  account's *current* database role/status (`JwtAuthenticationFilter`
  re-loads the account on every request — see "Request Authentication"
  above), never a JWT claim taken at face value. A suspended
  moderator's still-unexpired token loses access on the very next
  request — verified live, not just reasoned about, during manual
  verification.
- A moderator/admin can never review their own contribution
  (`403 SELF_REVIEW_NOT_ALLOWED`), checked against the current database
  owner column, with no exemption for `ADMIN` — confirmed by a
  dedicated test per role.
- No moderation endpoint accepts a client-supplied reviewer identity,
  `reviewedAt`, `resultingResourceId`, or final status — every one of
  those is assigned only inside the review transaction, from the
  authenticated principal and the transaction's own outcome.
- Concurrency is a real security property here, not just a correctness
  one: without it, two moderators racing the same item could each
  believe they made the authoritative decision. A `PESSIMISTIC_WRITE`
  row lock (not an application-level pre-check) makes the database
  transaction itself the arbiter — proven with an actual two-thread
  concurrent-transaction test, not reasoning alone.
- A failed publication or correction application rolls back the entire
  review transaction — no partial resource mutation, and the
  contribution is never marked `APPROVED` when the effect it claims to
  have happened did not.
- Moderation audit history (`moderation_audit_events`,
  `/audit-events` routes) is moderator/admin-only and never reachable
  from any owner-facing or public route — confirmed live (`403` for a
  contribution's own owner attempting the audit route).

## Organization Authorization and Ownership Concurrency (Milestone 10A)

Full design: [ADR-017](../decisions/ADR-017-organization-identity-and-ownership.md).

- The `ORGANIZATION` role and a `VERIFIED` organization profile are two
  independently-checked facts everywhere they matter — holding the
  role alone never grants claim-submission authority; every claim
  operation re-checks the current account's own organization's
  `verificationStatus` fresh, never from a cached/earlier check.
- `/api/v1/admin/organizations/**` and
  `/api/v1/admin/resource-ownership-claims/**` require `ADMIN`
  specifically, not `ADMIN`/`MODERATOR` like `/api/v1/moderation/**` —
  a deliberately narrower authorization boundary for a
  higher-trust decision (verifying a real-world identity and granting
  ownership of existing public data).
- An `ADMIN` can never verify, reject, suspend, or decide a claim for
  their own organization (`403 SELF_REVIEW_NOT_ALLOWED`), checked
  against the current database owner column, with no exemption —
  reusing the identical check Milestone 9A already proved correct per
  role.
- `resources.organization_id` is the only place any response reads
  current ownership from — no code path ever infers ownership from a
  claim's own `status`, which prevents a rejected/withdrawn/stale claim
  record from ever being mistaken for a live ownership grant.
- Claim approval is a real security property, not just a correctness
  one: without locking the *target resource* row (in addition to the
  claim row), two different organizations' claims could both read
  "unowned" and both be approved, corrupting ownership. Proven safe
  with an actual two-thread concurrent test racing two different claim
  ids against the same resource, not reasoning alone.
- No claim/organization endpoint accepts a client-supplied
  `organizationId`, `ownerUserId`, verification status, or reviewer
  identity — every one of those is assigned only inside the relevant
  transaction, from the authenticated principal and the transaction's
  own outcome.
- Organization/ownership audit history (`organization_audit_events`,
  `/audit-events` routes) is `ADMIN`-only and never reachable from any
  owner-facing or public route.
- Suspending an organization is deliberately not a "revoke everything"
  operation: it never deactivates or unassigns a resource the
  organization already owns — only its own public profile and public
  resource attribution become unavailable, an intentionally narrow
  blast radius (see ADR-017's "Organization Suspension").

## See Also

- [ADR-007: User Identity and Password Hashing](../decisions/ADR-007-user-identity-and-password-hashing.md)
- [ADR-008: Authentication Session Architecture](../decisions/ADR-008-authentication-session-architecture.md)
- [ADR-009: Request Authentication and Role Authorization](../decisions/ADR-009-request-authentication-and-role-authorization.md)
- [ADR-006: Frontend-Backend Connectivity (CORS)](../decisions/ADR-006-frontend-backend-connectivity.md)
- [ADR-012: PostGIS Resource Locations and Nearby-Search Design](../decisions/ADR-012-postgis-nearby-search-design.md)
- [ADR-016: Moderation Workflow Design](../decisions/ADR-016-moderation-workflow-design.md)
- [ADR-017: Organization Identity and Ownership](../decisions/ADR-017-organization-identity-and-ownership.md)
- [ADR-013: Interactive Map and Geolocation Design](../decisions/ADR-013-interactive-map-and-geolocation-design.md)
- [ADR-014: Saved Resources Design](../decisions/ADR-014-saved-resources-design.md)
- [ADR-015: Community Contribution Workflows Design](../decisions/ADR-015-community-contribution-workflows-design.md)
- [Backend Architecture](backend-architecture.md)
- [Frontend Architecture](frontend-architecture.md)
- [API Documentation](../api/README.md)
