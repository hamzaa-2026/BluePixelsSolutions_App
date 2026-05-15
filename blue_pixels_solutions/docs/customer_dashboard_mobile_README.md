# Customer dashboard on mobile — documentation index

Explains why the web Customer dashboard needs a **mobile-first redesign** (not “impossible” on Flutter) and collects **scope, API contract sketch, session rules, and UX wireframes** for implementation.

## Swagger (source of truth)

| API | Base | Swagger UI |
|-----|------|------------|
| **Customer / Finance** (dashboard, modules, workflows aligned with mobile `API_BASE_URL`) | `http://91.208.122.133:9091` | [http://91.208.122.133:9091/swagger/index.html](http://91.208.122.133:9091/swagger/index.html) |
| **Admin / Auth** (account, login, company selection aligned with mobile `AUTH_API_BASE_URL`) | `http://91.208.122.133:8081` | [http://91.208.122.133:8081/swagger/index.html](http://91.208.122.133:8081/swagger/index.html) |

Publish any new Customer-mobile dashboard or aggregated endpoints on **9091** Swagger so the Flutter app stays in sync with the contract.

| Document | Purpose |
|----------|---------|
| [customer_dashboard_mobile_v1_scope.md](customer_dashboard_mobile_v1_scope.md) | **P0/P1/P2** priorities: KPIs, chart, which recent tables, non-goals. |
| [customer_dashboard_mobile_openapi.yaml](customer_dashboard_mobile_openapi.yaml) | **OpenAPI 3** sketch: existing `AccAccountDashboard/*` + proposed aggregated endpoint. |
| [customer_dashboard_mobile_filters_and_session.md](customer_dashboard_mobile_filters_and_session.md) | **FY/month/branch** mapping notes and **web vs mobile auth** parity checklist. |
| [customer_dashboard_mobile_ux_layout.md](customer_dashboard_mobile_ux_layout.md) | **Approved** single-screen wireframe (tabs, KPI carousel, chart). |

**Sample JSON** for the proposed aggregated payload: [`test/fixtures/customer_dashboard_mobile_sample.json`](../test/fixtures/customer_dashboard_mobile_sample.json).

**URL strategy & registry:** [`endpoint_registry.md`](endpoint_registry.md) · [approvals_workflow_queue_9091.md](approvals_workflow_queue_9091.md) · [admin_auth_token_audit.md](admin_auth_token_audit.md) · [webview_policy.md](webview_policy.md)

**Flutter references:** [`lib/src/core/config/app_config.dart`](../lib/src/core/config/app_config.dart), [`lib/src/features/dashboard/data/finance_dashboard_api.dart`](../lib/src/features/dashboard/data/finance_dashboard_api.dart), [`lib/src/features/dashboard/presentation/dashboard_page.dart`](../lib/src/features/dashboard/presentation/dashboard_page.dart).
