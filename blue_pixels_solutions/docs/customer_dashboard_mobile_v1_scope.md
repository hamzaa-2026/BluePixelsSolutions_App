# Customer web dashboard — mobile v1 scope (priority)

This document prioritizes what to ship first when approximating the EstateSuite **Customer** web dashboard (e.g. `http://91.208.122.133:9090/Customer`) in the Flutter app. It is a **product scope** list for engineering and backend alignment.

## Reference (web)

The web screen typically combines:

- Global filters (financial year, month, search).
- KPI summary tiles (sales MTD, receipts, PR invoices, PR payments).
- A multi-series **monthly trend** chart (last 12 months).
- Multiple **recent activity** tables (sales invoices, sale receipts, PR invoices, PR payments).
- A large **module sidebar** (Workflow, Finance, CRM, etc.).

## Mobile v1 — must-have (P0)

| Area | Web behavior | Mobile v1 intent |
|------|----------------|------------------|
| **KPI row** | Four summary cards | **Horizontal scroll** of compact cards (same four metrics if APIs provide them). |
| **Recent Sales Invoices** | Table | **Top 5–10 rows** on home; **“See all”** → list/detail flow when APIs exist. |
| **Period context** | FY + month | Single **period selector** (month picker or FY + month) driving all widgets; see [customer_dashboard_mobile_filters_and_session.md](customer_dashboard_mobile_filters_and_session.md). |

## Mobile v1 — should-have (P1)

| Area | Mobile v1 intent |
|------|------------------|
| **Monthly trend chart** | One chart, **simplified legend** (max 3–4 series on small screens or user-toggle series). |
| **Recent Sale Receipts** | Same pattern as invoices: preview + see all. |
| **Recent PR Invoices / PR Payments** | Same pattern; can be **tabs** under “Recents” to avoid four simultaneous tables. |

## Mobile v1 — could-have (P2)

- **Global search** parity with web header search (depends on backend search API).
- **Deep links** from KPI cards to filtered lists.
- **Offline-friendly** cached last dashboard (optional).

## Explicit non-goals for v1

- **Pixel-perfect** reproduction of the web layout (multi-column + full sidebar on one scroll).
- **Every sidebar module** on the home screen (modules stay in **drawer / main menu**, not cloned as a second sidebar).
- **Full-screen analytics** equal to desktop chart density without a dedicated “expand chart” affordance.

## Backend dependency

Any KPI, chart series, or table row **must** come from **documented JSON** on the same base URL the app uses (`AppConfig.apiBaseUrl`, default Finance `:9091`). Authoritative API docs: [Customer / Finance Swagger (9091)](http://91.208.122.133:9091/swagger/index.html), [Admin / Auth Swagger (8081)](http://91.208.122.133:8081/swagger/index.html). Also see [customer_dashboard_mobile_README.md](customer_dashboard_mobile_README.md), [customer_dashboard_mobile_openapi.yaml](customer_dashboard_mobile_openapi.yaml), and [customer_dashboard_mobile_sample.json](../test/fixtures/customer_dashboard_mobile_sample.json).

## Next step after v1

Expand “See all” lists, add PR drill-downs, and align numbers with web **only after** session and date rules match the backend contract.
