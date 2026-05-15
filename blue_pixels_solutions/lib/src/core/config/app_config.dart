class AppConfig {
  static const String tenantId = String.fromEnvironment(
    'TENANT_ID',
    defaultValue: 'tenant_demo',
  );

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    // Default to the Finance API (can be overridden via --dart-define).
    defaultValue: 'http://91.208.122.133:9091',
  );

  static const String authBaseUrl = String.fromEnvironment(
    'AUTH_API_BASE_URL',
    // Account/login and company selection live on the auth/core API.
    defaultValue: 'http://91.208.122.133:8081',
  );
}
