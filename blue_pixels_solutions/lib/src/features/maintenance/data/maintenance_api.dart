import 'dart:convert';
import '../../../core/network/api_client.dart';
import '../../../core/storage/app_storage.dart';
import '../domain/maintenance_models.dart';

class MaintenanceApi {
  final String baseUrl;
  MaintenanceApi({this.baseUrl = 'http://91.208.122.133:8081'});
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
