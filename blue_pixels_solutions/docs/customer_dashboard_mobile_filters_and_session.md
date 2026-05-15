# Customer dashboard — filters, FY/month, branch, and auth parity

This document explains how **time range and identity** should align between the **web Customer portal** (often `:9090`) and the **Flutter app** (Finance API `API_BASE_URL`, default `:9091` per [`app_config.dart`](../lib/src/core/config/app_config.dart)).

## Swagger

| Role | Swagger UI |
|------|------------|
| **Customer / Finance** (dashboard, company data, finance modules) | [http://91.208.122.133:9091/swagger/index.html](http://91.208.122.133:9091/swagger/index.html) |
| **Admin / Auth** (login, accounts, tenant/core) | [http://91.208.122.133:8081/swagger/index.html](http://91.208.122.133:8081/swagger/index.html) |

## Two hosts

| Surface | Typical base | Notes |
|---------|--------------|--------|
| Web Customer UI | `http://91.208.122.133:9090` | Browser session (cookies), MVC-style pages. |
| Mobile + existing dashboard APIs | `http://91.208.122.133:9091` (default) | Bearer token + `X-Tenant-Id` on Finance calls in [`finance_dashboard_api.dart`](../lib/src/features/dashboard/data/finance_dashboard_api.dart). Contract: [9091 Swagger](http://91.208.122.133:9091/swagger/index.html). |
| Mobile auth / company pick (when not on 9091) | `http://91.208.122.133:8081` (default `AUTH_API_BASE_URL`) | See AppConfig. Contract: [8081 Swagger](http://91.208.122.133:8081/swagger/index.html). |

**Risk:** If `:9090` and `:9091` use different databases, builds, or authorization rules, **numbers will never match** until both use the same backend slice. Product should confirm one source of truth or document deltas.

## Mobile app session (today)

After login, the app persists (via `AppStorage`):

- **Bearer token** — sent as `Authorization` on API client requests.
- **CompanyId** — required for `POST /api/AccAccountDashboard/dashboard` and `realestate`.
- **BranchId** — stored when user selects a branch; some endpoints add branch headers (see approvals and other features).
- **UserId**, user profile fields — for profile and other modules.

The Finance dashboard loader in [`dashboard_page.dart`](../lib/src/features/dashboard/presentation/dashboard_page.dart) currently calls `fetchDashboard` / `fetchRealEstate` **without** `DateFrom` / `DateTo`, so the **server default period** applies until the UI passes explicit dates.

## Web FY / month filters — recommended mapping

Until the backend publishes authoritative rules, use this **client-side convention** for parity:

1. **Month selection (e.g. “MAY 2026”)**  
   - `DateFrom` = first day of month 00:00:00 local or UTC **as specified by API team** (pick one; document in Swagger).  
   - `DateTo` = first day of **next** month 00:00:00 exclusive, **or** last instant of month inclusive—**must match server** expectations.

2. **Financial year (e.g. “FY 2026”)**  
   - Map FY to `[fyStart, fyEnd]` per company calendar (e.g. Jan–Dec vs Apr–Mar). **Do not guess** in production: backend should expose **FiscalPeriod** metadata or accept `FiscalYearId` on the proposed aggregated endpoint (see OpenAPI sketch).

3. **Branch**  
   - If web filters by branch, mobile should send **the same identifier** (`BranchId`) in the dashboard request body or header **as agreed in the API contract**.

## Auth parity checklist

- [ ] Same **user** sees same **company** context on web and mobile after login.
- [ ] **Tenant** header (`X-Tenant-Id` / `TENANT_ID` dart-define) matches the web tenant for that deployment.
- [ ] **Role / claim** rules: if web hides PR payments for a role, mobile APIs must enforce the same (not UI-only).
- [ ] Token lifetime / refresh: mobile must handle expiry consistently with web session timeout.

## Follow-up for backend

Publish field semantics on the correct Swagger:

- **Customer / Finance (`:9091`):** [http://91.208.122.133:9091/swagger/index.html](http://91.208.122.133:9091/swagger/index.html) — e.g. `DateFrom` / `DateTo` for `AccAccountDashboard` and any new Customer-mobile aggregated endpoint; optional `BranchId`, `FiscalYear`, `FiscalMonth` once implemented.
- **Admin / Auth (`:8081`):** [http://91.208.122.133:8081/swagger/index.html](http://91.208.122.133:8081/swagger/index.html) — login, token, and tenant flows used before Finance calls.
