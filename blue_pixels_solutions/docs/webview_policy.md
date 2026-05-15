# WebView and external browser policy (EstateSuite mobile)

## Default rule

**Primary flows use JSON APIs on `AppConfig.apiBaseUrl` (Customer Finance, default `:9091`) and `AppConfig.authBaseUrl` (Admin/Auth, default `:8081`).** See [`endpoint_registry.md`](endpoint_registry.md) and Swagger:

- [9091 Swagger](http://91.208.122.133:9091/swagger/index.html)
- [8081 Swagger](http://91.208.122.133:8081/swagger/index.html)

Do **not** embed the full web ERP (`http://91.208.122.133:9090/...`) as the main app shell in a WebView.

## Allowed exceptions (product-approved only)

Use **`url_launcher`** (external browser) or a **dedicated, bounded WebView** screen only for:

- Static content (privacy policy, terms, marketing pages).
- Legacy reports or print views **explicitly** signed off by product when no JSON API exists yet.
- One-off SSO handoffs where native cannot complete the flow (document limitations and timeouts).

Each exception should be **listed by URL pattern** in release notes or internal wiki when added.

## Rationale

- **Session model**: browser cookies on `:9090` do not match the app’s **Bearer** token model on `:9091` without extra SSO work.
- **UX**: HTML dashboards are not sized for phones; native or JSON-driven screens follow [customer_dashboard_mobile_ux_layout.md](customer_dashboard_mobile_ux_layout.md).
- **Security**: WebView increases surface area (mixed content, cookie leakage); external browser keeps banking-grade flows in the user’s chosen browser when possible.

## Implementation note

If a feature is blocked pending a web page, the correct fix is a **9091 (or documented BFF) JSON endpoint**, not a permanent WebView wrapper.
