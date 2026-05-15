# Next steps verification (for you and QA)

Use this after token refresh, `SetModuleSeries` body fixes, and admin vs customer routing changes.

## 1. Customer drawer (`SetModuleSeries`)

**You report (one line, no secrets):** e.g. “Drawer shows N modules” or “Still empty after Retry.”

Steps:

1. Log in as a **customer** user with **company + branch** selected.
2. Open **Dashboard**, open the **drawer** (hamburger).
3. Confirm **Approvals** always appears under “Main”.
4. Below that, either module tiles appear or the **empty state** with **Retry loading modules** (calls `SetModuleSeries` again).

If still empty, likely causes: no rows in DB for that company, wrong `X-Tenant-Id` vs server, or user not authorized—backend can confirm.

## 2. If empty — redacted evidence for developers

**Do not paste JWTs.** Share only:

| Field | Example (safe) |
|-------|----------------|
| HTTP status | `200` |
| `ResponseType` / message | `Success`, `Record Get Successfully` |
| `ResponseObject` shape | `[]` or `[{...}]` truncated |
| `companyId` in path | `9` |
| `X-Tenant-Id` sent | must match app `TENANT_ID` / default in `app_config.dart` |
| curl body used | `{"Skip":0,"Take":500,"IsCountQuery":false,"IsSummaryQuery":false}` |

**Redacted curl template** (replace placeholders locally):

```bash
curl.exe -s -X POST "http://91.208.122.133:9091/api/SetModuleSeries/getbycompanyid/COMPANY_ID" ^
  -H "Content-Type: application/json" ^
  -H "X-Tenant-Id: YOUR_TENANT" ^
  -H "Authorization: Bearer YOUR_TOKEN_HERE" ^
  -d "{\"Skip\":0,\"Take\":500,\"IsCountQuery\":false,\"IsSummaryQuery\":false}"
```

## 3. Admin main menu

1. Log in as **admin** (no companies, or menus without branch).
2. Confirm **main menu** shows **SysMenu** tiles (not the customer Leasing/Finance/Support grid).
3. Tap a tile and confirm **MenuPage** opens.

## 4. Pick next priority (reply to the team)

Check one and add notes:

- [ ] **Customer web dashboard parity** on mobile (KPIs, recents, chart) — needs 9091 contracts.
- [ ] **WorkflowAllocation/pending** on server + app queue only.
- [ ] **Release / signing** — `flutter build apk --release`, env `dart-define`s.
- [ ] **Bugfix-only** pass (list issues).
- [ ] **Other:** _________________________

**Recorded choice (optional):** _Team fills a checkbox above when decided._

## 5. Repo verification (no device)

Use this to confirm wiring before or after device runs in §1–3. It does **not** replace logging in on a phone.

**Automated (from `blue_pixels_solutions/`):**

- `flutter test test/finance_workflow_test.dart` — approvals / workflow queue parsing and related helpers.
- `flutter analyze` on: `dashboard_page.dart`, `dashboard_drawer.dart`, `start_gate.dart`, `main_menu_page.dart` — expect no issues.

**Code paths (customer drawer / SetModuleSeries):**

- [`dashboard_drawer.dart`](../lib/src/features/dashboard/presentation/dashboard_drawer.dart): **Approvals** entry + empty copy pointing to this doc + **Retry** calling `onReloadMenus`.
- [`dashboard_page.dart`](../lib/src/features/dashboard/presentation/dashboard_page.dart): `_devExtremeSetModuleSeriesLoadBody`, POST `SetModuleSeries/getbycompanyid/{companyId}`, `_reloadMenuLeaves` passed as `onReloadMenus`.

**Code paths (admin vs customer):**

- [`start_gate.dart`](../lib/src/features/auth/presentation/start_gate.dart): prefers `MainMenuPage` with **empty** `branchName` when token + `groupedMenusJson` + branch empty (admin not mixed with stale customer session).
- [`main_menu_page.dart`](../lib/src/features/dashboard/presentation/main_menu_page.dart): `_loadMenus()` only when **not** customer portal (`branchName` empty); customer grid when branch is set; `MenuPage` from admin tiles via `_open`.

## §2 follow-up (redacted curl)

Only if §1 reports **still empty after Retry**. Until then, skip §2 evidence collection.

## References

- [endpoint_registry.md](endpoint_registry.md) — SetModuleSeries pitfall row.
- [dashboard_page.dart](../lib/src/features/dashboard/presentation/dashboard_page.dart) — `_devExtremeSetModuleSeriesLoadBody`, `_reloadMenuLeaves`.
