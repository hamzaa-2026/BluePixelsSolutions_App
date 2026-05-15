# Mobile API endpoint registry

Maps Flutter feature modules to **base URL** and **path** conventions. Authoritative contracts:

- **Customer / Finance:** [http://91.208.122.133:9091/swagger/index.html](http://91.208.122.133:9091/swagger/index.html)
- **Admin / Auth:** [http://91.208.122.133:8081/swagger/index.html](http://91.208.122.133:8081/swagger/index.html)

Runtime configuration: [`lib/src/core/config/app_config.dart`](../lib/src/core/config/app_config.dart) (`API_BASE_URL`, `AUTH_API_BASE_URL`, `TENANT_ID` via `--dart-define`).

## Admin vs customer in the app

- **Customer portal** [`MainMenuPage`](../lib/src/features/dashboard/presentation/main_menu_page.dart): non-empty **branch name** (after company + branch selection). Shows the fixed customer module grid; list/detail APIs use **`apiBaseUrl`** (9091) for ledger, properties, tenants, etc.
- **Admin main menu**: **empty branch name** (admin login or menus without branch). Shows **SysMenu** tiles from `groupedMenusJson`. [`StartGate`](../lib/src/features/auth/presentation/start_gate.dart) prefers this path when **menus exist and branch is empty** so admin is not mixed with a stale customer session.
- Session flag: [`AppStorage.saveCustomerPortalSession`](../lib/src/core/storage/app_storage.dart) mirrors the above for diagnostics and cold start.

| Feature / API class | Base (`AppConfig`) | Representative paths | Notes |
|---------------------|-------------------|------------------------|--------|
| [`AuthApi`](../lib/src/features/auth/data/auth_api.dart) | `authBaseUrl` | `/api/Account/login`, `/api/Account/selectCompany`, `/api/Account/forgetpassword`, `/api/Account/confirmresetpassword` | `X-Tenant-Id` on requests. |
| [`FinanceDashboardApi`](../lib/src/features/dashboard/data/finance_dashboard_api.dart) | `apiBaseUrl` | `POST /api/AccAccountDashboard/dashboard`, `POST /api/AccAccountDashboard/realestate` | `X-Tenant-Id`; optional `DateFrom` / `DateTo` (wired from dashboard month picker). |
| Dashboard menus (inline `http` in [`dashboard_page.dart`](../lib/src/features/dashboard/presentation/dashboard_page.dart)) | `apiBaseUrl` | `POST /api/SetModuleSeries/getbycompanyid/{companyId}` | Body must be a **data** DevExtreme load: `Skip` / `Take` (PascalCase), not Swagger’s count template (`Take: 0`, `IsCountQuery: true`) or `ResponseObject` is often `[]`. See `_devExtremeSetModuleSeriesLoadBody` in that file. |
| [`UserApi`](../lib/src/features/user/data/user_api.dart) | `apiBaseUrl` | `GET /api/User/getbyid/{id}` | Bearer + `X-Tenant-Id`. |
| [`BranchApi`](../lib/src/features/branches/data/branch_api.dart) | `apiBaseUrl` | `GET /api/SysBranch/getbranchbycompanyid/...`, `SysBranchUser/...` | Defaults to `AppConfig.apiBaseUrl` (no hard-coded host). |
| [`ApprovalsApi`](../lib/src/features/approvals/data/approvals_api.dart) | `apiBaseUrl` | `POST /api/WorkflowAllocation/pending`, `POST .../add`, `GET .../getbyid/...`, `Workflow*`, `/{DocumentType}/getbycompanyid/...` | Pending queue: see [approvals_workflow_queue_9091.md](approvals_workflow_queue_9091.md). |
| [`AccountingApi`](../lib/src/features/accounting/data/accounting_api.dart) | `apiBaseUrl` | `GET /api/Ledger?companyId=...` | Customer portal lists; same bearer as other 9091 calls. |
| [`PropertyApi`](../lib/src/features/properties/data/property_api.dart) | `apiBaseUrl` | `GET /api/Properties`, `GET /api/Properties/{id}`, availability | Customer portal; override `baseUrl` only if Swagger shows a path on another host. |
| [`MaintenanceApi`](../lib/src/features/maintenance/data/maintenance_api.dart) | `apiBaseUrl` | `GET /api/WorkOrders?companyId=...` | Customer portal. |
| [`MessagingApi`](../lib/src/features/messaging/data/messaging_api.dart) | `apiBaseUrl` | `GET /api/Messages/threads?companyId=...` | Customer portal. |
| [`TenantApi`](../lib/src/features/tenants/data/tenant_api.dart) | `apiBaseUrl` | `GET /api/Tenants?companyId=...` | Customer portal. |

### SetModuleSeries / Swagger pitfall

The 9091 Swagger **Try it out** template for `DevExtreme.AspNet.Mvc.DataSourceLoadOptions` often includes `Take: 0` and `IsCountQuery` / `IsSummaryQuery` set to `true`. That yields HTTP 200 with **`ResponseObject: []`**. For menu rows, POST a **plain data load** (e.g. `Skip`, `Take`, optional explicit `IsCountQuery` / `IsSummaryQuery` as `false`) as in the Flutter helper `_devExtremeSetModuleSeriesLoadBody`. Full QA steps: [next_steps_verification_checklist.md](next_steps_verification_checklist.md).

## Web Customer portal (not an API client)

| URL | Role |
|-----|------|
| `http://91.208.122.133:9090` (e.g. `/Customer`) | **UX reference only** — do not treat as JSON API; use 9091 Swagger for mobile data. |

## Hard-coded host audit

As of this registry, feature `*_api.dart` files use **`AppConfig.apiBaseUrl`** or **`AppConfig.authBaseUrl`** defaults only (no embedded `http://91.208...` literals). Defaults remain in `app_config.dart` for build-time overrides.
