import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import '../domain/login_models.dart';
import '../../../core/config/app_config.dart';

/// API layer for authentication and company selection.
/// - Provides login() and selectCompany() with typed responses.
/// - Uses a configurable baseUrl.
/// - Applies 15s timeouts and defensive parsing for resilience.
class AuthApi {
  final String baseUrl;
  final String? tenantId;
  const AuthApi({this.baseUrl = AppConfig.authBaseUrl, this.tenantId});

  static const Duration _connectTimeout = Duration(seconds: 30);
  static const Duration _loginTimeout = Duration(seconds: 45);

  Future<String?> forgetPassword({required String email}) async {
    final uri = Uri.parse('$baseUrl/api/Account/forgetpassword');
    try {
      final headers = <String, String>{'Content-Type': 'application/json'};
      if (tenantId != null && tenantId!.isNotEmpty) {
        headers['X-Tenant-Id'] = tenantId!;
      }
      final res = await http
          .post(
            uri,
            headers: headers,
            body: jsonEncode(<String, dynamic>{
              'email': email,
              // Remaining fields are optional per swagger.
              'password': null,
              'confirmPassword': null,
              'resetPasswordToken': null,
              'isValidUser': true,
            }),
          )
          .timeout(_connectTimeout);

      if (res.statusCode != 200) {
        throw Exception(
          'Forget password failed: HTTP ${res.statusCode} at $uri',
        );
      }

      // Response schema isn't declared; commonly wrapped as { responseObject: ... }.
      final decoded = jsonDecode(res.body);
      if (decoded is Map) {
        final obj = decoded['responseObject'] ?? decoded['ResponseObject'];
        if (obj is String && obj.trim().isNotEmpty) return obj.trim();
        if (obj is Map) {
          final token = obj['token'] ?? obj['resetPasswordToken'];
          if (token is String && token.trim().isNotEmpty) return token.trim();
        }
      }
      return null;
    } on TimeoutException {
      throw Exception('Forget password failed: timeout connecting to $uri.');
    } catch (e) {
      throw Exception('Forget password failed: $e');
    }
  }

  Future<void> confirmResetPassword({
    required String email,
    required String token,
    required String password,
    required String confirmPassword,
  }) async {
    final uri = Uri.parse('$baseUrl/api/Account/confirmresetpassword');
    try {
      final headers = <String, String>{'Content-Type': 'application/json'};
      if (tenantId != null && tenantId!.isNotEmpty) {
        headers['X-Tenant-Id'] = tenantId!;
      }
      final res = await http
          .post(
            uri,
            headers: headers,
            body: jsonEncode(<String, dynamic>{
              'email': email,
              'password': password,
              'confirmPassword': confirmPassword,
              'token': token,
            }),
          )
          .timeout(_connectTimeout);

      if (res.statusCode != 200) {
        throw Exception(
          'Reset password failed: HTTP ${res.statusCode} at $uri',
        );
      }
    } on TimeoutException {
      throw Exception('Reset password failed: timeout connecting to $uri.');
    } catch (e) {
      throw Exception('Reset password failed: $e');
    }
  }

  Future<LoginResponse> login({
    required String username,
    required String password,
  }) async {
    final uri = Uri.parse('$baseUrl/api/Account/login');
    try {
      // Build request with JSON body and content type.
      final headers = <String, String>{'Content-Type': 'application/json'};
      if (tenantId != null && tenantId!.isNotEmpty) {
        headers['X-Tenant-Id'] = tenantId!;
      }
      final res = await http
          .post(
            uri,
            headers: headers,
            body: jsonEncode({'userName': username, 'password': password}),
          )
          .timeout(_loginTimeout);
      // Handle non-200 responses gracefully.
      if (res.statusCode != 200) {
        throw Exception('Login failed: HTTP ${res.statusCode} at $uri');
      }
      // Parse JSON and extract responseObject.
      final Map<String, dynamic> body =
          jsonDecode(res.body) as Map<String, dynamic>;
      final obj = body['responseObject'] as Map<String, dynamic>?;
      if (obj == null) {
        throw Exception('Login failed: invalid response format at $uri');
      }
      return LoginResponse.fromJson(obj);
    } on TimeoutException {
      throw Exception(
        'Login failed: timeout connecting to $uri. Check device connectivity/firewall.',
      );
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
    if (tenantId != null && tenantId!.isNotEmpty) {
      headers['X-Tenant-Id'] = tenantId!;
    }
    if (token != null && token.isNotEmpty) {
      // Pass token in Authorization header when available.
      headers['Authorization'] = 'Bearer $token';
    }
    try {
      final res = await http
          .post(
            uri,
            headers: headers,
            body: jsonEncode({'companyId': companyId, 'userName': userName}),
          )
          .timeout(_connectTimeout);
      if (res.statusCode != 200) {
        throw Exception(
          'Select company failed: HTTP ${res.statusCode} at $uri',
        );
      }
      final Map<String, dynamic> body =
          jsonDecode(res.body) as Map<String, dynamic>;
      final obj = body['responseObject'] as Map<String, dynamic>?;
      if (obj == null) {
        throw Exception(
          'Select company failed: invalid response format at $uri',
        );
      }
      return SelectCompanyResponse.fromJson(obj);
    } on TimeoutException {
      throw Exception(
        'Select company failed: timeout connecting to $uri. Check device connectivity/firewall.',
      );
    } catch (e) {
      throw Exception('Select company failed: $e');
    }
  }
}
