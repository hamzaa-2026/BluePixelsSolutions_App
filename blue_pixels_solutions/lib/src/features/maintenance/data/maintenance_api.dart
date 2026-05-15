import 'dart:convert';

import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/app_storage.dart';
import '../domain/maintenance_models.dart';

class MaintenanceApi {
  final String baseUrl;
  MaintenanceApi({this.baseUrl = AppConfig.apiBaseUrl});
  Future<ApiClient> _client() async {
    final token = await AppStorage.getToken();
    return ApiClient(baseUrl: baseUrl, token: token);
  }
  Future<List<WorkOrder>> list({required int companyId}) async {
    final client = await _client();
    final res = await client.get('/api/WorkOrders?companyId=$companyId');
    if (res.statusCode != 200) return [];
    final body = jsonDecode(res.body);
    final list = body is List ? body : (body['responseObject'] ?? body['ResponseObject'] ?? []);
    return List<Map<String, dynamic>>.from(list).map(WorkOrder.fromJson).toList();
  }
}
