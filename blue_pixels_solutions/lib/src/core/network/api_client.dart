import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiClient {
  final String baseUrl;
  final String? token;
  ApiClient({required this.baseUrl, this.token});

  Map<String, String> _headers([Map<String, String>? extra]) {
    final h = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (token != null && token!.isNotEmpty) {
      h['Authorization'] = 'Bearer $token';
    }
    if (extra != null) h.addAll(extra);
    return h;
  }

  Future<http.Response> get(String path, {Map<String, String>? headers}) {
    final uri = Uri.parse('$baseUrl$path');
    return http.get(uri, headers: _headers(headers));
  }

  Future<http.Response> post(String path, {Object? body, Map<String, String>? headers}) {
    final uri = Uri.parse('$baseUrl$path');
    return http.post(uri, headers: _headers(headers), body: body is String ? body : jsonEncode(body ?? {}));
    }

  Future<http.Response> put(String path, {Object? body, Map<String, String>? headers}) {
    final uri = Uri.parse('$baseUrl$path');
    return http.put(uri, headers: _headers(headers), body: body is String ? body : jsonEncode(body ?? {}));
  }

  Future<http.Response> delete(String path, {Object? body, Map<String, String>? headers}) {
    final uri = Uri.parse('$baseUrl$path');
    return http.delete(uri, headers: _headers(headers), body: body is String ? body : jsonEncode(body ?? {}));
  }
}
