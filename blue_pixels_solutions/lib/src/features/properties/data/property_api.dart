import 'dart:convert';

import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/app_storage.dart';
import '../domain/property_models.dart';
import '../domain/property_availability.dart';

class PropertyApi {
  final String baseUrl;
  PropertyApi({this.baseUrl = AppConfig.apiBaseUrl});
  Future<ApiClient> _client() async {
    final token = await AppStorage.getToken();
    return ApiClient(baseUrl: baseUrl, token: token);
  }
  Future<List<Property>> list({required int companyId}) async {
    final client = await _client();
    final res = await client.get('/api/Properties?companyId=$companyId');
    if (res.statusCode != 200) return [];
    final body = jsonDecode(res.body);
    final list = body is List ? body : (body['responseObject'] ?? body['ResponseObject'] ?? []);
    return List<Map<String, dynamic>>.from(list).map(Property.fromJson).toList();
  }
  Future<Property?> getById({required String id}) async {
    final client = await _client();
    final res = await client.get('/api/Properties/$id').timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) return null;
    final body = jsonDecode(res.body);
    final obj = body is Map ? (body['responseObject'] ?? body['ResponseObject'] ?? body) : body;
    return Property.fromJson(Map<String, dynamic>.from(obj));
  }

  Future<List<PropertyAvailability>> availability({required int companyId}) async {
    final client = await _client();
    final res = await client.get('/api/Properties/availability?companyId=$companyId&reservationStatus=Active');
    if (res.statusCode != 200) return [];
    final body = jsonDecode(res.body);
    final list = body is List ? body : (body['responseObject'] ?? body['ResponseObject'] ?? []);
    return List<Map<String, dynamic>>.from(list).map(PropertyAvailability.fromJson).toList();
  }
}
