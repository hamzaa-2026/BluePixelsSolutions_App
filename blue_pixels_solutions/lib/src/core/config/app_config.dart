class AppConfig {
  static const String tenantId =
      String.fromEnvironment('TENANT_ID', defaultValue: 'tenant_demo');

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    // Default to the new gateway base URL (can be overridden via --dart-define).
    defaultValue: 'http://100.98.132.98:9090',
  );
}

