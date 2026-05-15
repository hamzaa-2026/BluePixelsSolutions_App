import 'dart:convert';
import 'dart:async';

import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../domain/user_models.dart';

class UserApi {
  final String baseUrl;
  const UserApi({this.baseUrl = AppConfig.apiBaseUrl});

  Future<UserProfile> getById({
    required int id,
    required String token,
  }) async {
    final client = ApiClient(baseUrl: baseUrl, token: token);
    final path = '/api/User/getbyid/$id';

    try {
      final res = await client
          .get(
            path,
            headers: <String, String>{
              // Keep consistent with login/selectCompany calls.
              'X-Tenant-Id': AppConfig.tenantId,
            },
          )
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) {
        throw Exception('HTTP ${res.statusCode}');
      }
      final Map<String, dynamic> body = jsonDecode(res.body) as Map<String, dynamic>;
      final obj = body['responseObject'];
      if (obj is! Map) {
        throw Exception('Invalid responseObject');
      }
      return UserProfile.fromJson(Map<String, dynamic>.from(obj));
    } on TimeoutException {
      throw Exception('Timeout');
    }
  }
}

