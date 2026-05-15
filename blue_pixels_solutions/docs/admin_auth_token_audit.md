# Admin vs customer auth — token use across 8081 and 9091

## Flow summary

1. **Login** hits **`AppConfig.authBaseUrl`** (default `http://91.208.122.133:8081`) — [`AuthApi.login`](../lib/src/features/auth/data/auth_api.dart) → `POST /api/Account/login` with `X-Tenant-Id`.
2. Response `responseObject` is parsed into [`LoginResponse`](../lib/src/features/auth/domain/login_models.dart): includes **`token`**, **`userId`**, **`userType`**, **`userCompanies`**, **`groupedMenusList`**, etc.
3. The app persists the **same `token` string** (e.g. via `AppStorage`) for subsequent API calls.
4. **Finance / module APIs** use [`ApiClient`](../lib/src/core/network/api_client.dart) with **`AppConfig.apiBaseUrl`** (default `:9091`) and header **`Authorization: Bearer <token>`** plus **`X-Tenant-Id`** where implemented (e.g. [`UserApi`](../lib/src/features/user/data/user_api.dart), [`FinanceDashboardApi`](../lib/src/features/dashboard/data/finance_dashboard_api.dart)).

## Customer path (`StartGate` + `MainMenuPage`)

When **token + company + branch** names exist in storage, [`StartGate`](../lib/src/features/auth/presentation/start_gate.dart) routes to [`MainMenuPage`](../lib/src/features/dashboard/presentation/main_menu_page.dart) with a **non-empty branch name**. The UI shows the **customer portal** grid (leasing/finance/support shortcuts). Data screens use **`AppConfig.apiBaseUrl`** (9091) with the same Bearer token as other finance calls. [`AppStorage.saveCustomerPortalSession(true)`](../lib/src/core/storage/app_storage.dart) is set on this path and when a branch is chosen on [`BranchSelectPage`](../lib/src/features/auth/presentation/branch_select_page.dart).

## Admin-style path (`StartGate` + `MainMenuPage`)

When the user has **no branch** but **saved `groupedMenusJson`** (SysMenu tree from login or `selectCompany`), `StartGate` routes to **admin `MainMenuPage`** first (even if other fields look stale). The UI shows **Approvals** plus tiles built from **`top`** menu leaves, opening [`MenuPage`](../lib/src/features/dashboard/presentation/menu_page.dart) for CRUD. **`authBaseUrl`** is still used only for **account/auth** endpoints ([`AuthApi`](../lib/src/features/auth/data/auth_api.dart)); module operations hit **9091** via `apiBaseUrl` the same as customers.

If there are no grouped menus but **`userType`** is set (and still no company/branch), the previous admin fallback route still applies.

**Note:** Customer list APIs (`PropertyApi`, `AccountingApi`, etc.) default to **`apiBaseUrl`** for the customer portal. They are not tied to `authBaseUrl` unless you pass a different `baseUrl` after confirming a path exists only on 8081 in Swagger.

## Audit questions for backend (Swagger)

Confirm on [8081 Swagger](http://91.208.122.133:8081/swagger/index.html) and [9091 Swagger](http://91.208.122.133:9091/swagger/index.html):

1. Is the **login JWT** intended to authorize **9091** `ApiClient` requests as-is?
2. If not, is there a **token exchange** or second token issued after `selectCompany` that mobile should store instead?
3. Do **admin-only** roles get empty or partial data on 9091 by design (so the app should not assume finance endpoints always succeed)?

Until these are explicit, treat **401/403 on 9091** after a successful **8081** login as a **contract or role** issue, not a Flutter bug.
