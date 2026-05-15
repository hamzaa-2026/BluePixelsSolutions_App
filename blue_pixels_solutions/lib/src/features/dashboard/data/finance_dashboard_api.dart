import 'dart:convert';

import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_response.dart';

class FinanceDashboardApi {
  const FinanceDashboardApi();

  Future<Map<String, dynamic>> fetchDashboard({
    required String token,
    required int companyId,
    DateTime? dateFrom,
    DateTime? dateTo,
  }) async {
    final api = ApiClient(baseUrl: AppConfig.apiBaseUrl, token: token);
    final res = await api.post(
      '/api/AccAccountDashboard/dashboard',
      headers: const <String, String>{'X-Tenant-Id': AppConfig.tenantId},
      body: <String, dynamic>{
        'CompanyId': companyId,
        'DateFrom': dateFrom?.toIso8601String(),
        'DateTo': dateTo?.toIso8601String(),
      },
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Finance dashboard failed (HTTP ${res.statusCode}).');
    }
    return ApiResponse.asMap(jsonDecode(res.body));
  }

  Future<Map<String, dynamic>> fetchRealEstate({
    required String token,
    required int companyId,
    DateTime? dateFrom,
    DateTime? dateTo,
  }) async {
    final api = ApiClient(baseUrl: AppConfig.apiBaseUrl, token: token);
    final res = await api.post(
      '/api/AccAccountDashboard/realestate',
      headers: const <String, String>{'X-Tenant-Id': AppConfig.tenantId},
      body: <String, dynamic>{
        'CompanyId': companyId,
        'DateFrom': dateFrom?.toIso8601String(),
        'DateTo': dateTo?.toIso8601String(),
      },
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('RealEstate dashboard failed (HTTP ${res.statusCode}).');
    }
    return ApiResponse.asMap(jsonDecode(res.body));
  }
}
