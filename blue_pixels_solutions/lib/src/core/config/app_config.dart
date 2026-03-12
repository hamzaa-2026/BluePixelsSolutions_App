class AppConfig {
  static const String tenantId =
      String.fromEnvironment('TENANT_ID', defaultValue: 'tenant_demo');

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://91.208.122.133:8081',
  );
}

