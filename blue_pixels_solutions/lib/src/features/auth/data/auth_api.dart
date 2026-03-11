import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import '../domain/login_models.dart';

class AuthApi {
  final String baseUrl;
  const AuthApi({this.baseUrl = 'http://91.208.122.133:8081'});

  Future<LoginResponse> login({
    required String username,
    required String password,
  }) async {
    final uri = Uri.parse('$baseUrl/api/Account/login');
    try {
      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'userName': username, 'password': password}),
          )
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) {
        throw Exception('Login failed: HTTP ${res.statusCode} at $uri');
      }
      final Map<String, dynamic> body = jsonDecode(res.body) as Map<String, dynamic>;
      final obj = body['responseObject'] as Map<String, dynamic>?;
      if (obj == null) {
        throw Exception('Login failed: invalid response format at $uri');
      }
      return LoginResponse.fromJson(obj);
    } on TimeoutException {
      throw Exception('Login failed: timeout connecting to $uri. Check device connectivity/firewall.');
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  Future<SelectCompanyResponse> selectCompany({
    required int companyId,
    required String userName,
    String? token,
  }) async {
    final uri = Uri.parse('$baseUrl/api/Account/selectCompany');
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    try {
      final res = await http
          .post(
            uri,
            headers: headers,
            body: jsonEncode({'companyId': companyId, 'userName': userName}),
          )
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) {
        throw Exception('Select company failed: HTTP ${res.statusCode} at $uri');
      }
      final Map<String, dynamic> body = jsonDecode(res.body) as Map<String, dynamic>;
      final obj = body['responseObject'] as Map<String, dynamic>?;
      if (obj == null) {
        throw Exception('Select company failed: invalid response format at $uri');
      }
      return SelectCompanyResponse.fromJson(obj);
    } on TimeoutException {
      throw Exception('Select company failed: timeout connecting to $uri. Check device connectivity/firewall.');
    } catch (e) {
      throw Exception('Select company failed: $e');
    }
  }
}
