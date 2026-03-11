import 'dart:convert';
import '../../../core/network/api_client.dart';
import '../domain/branch_models.dart';

class BranchApi {
  final String baseUrl;
  BranchApi({this.baseUrl = 'http://91.208.122.133:9091'});

  Future<List<Branch>> getByCompanyId({
    required int companyId,
    required String token,
  }) async {
    final client = ApiClient(baseUrl: baseUrl, token: token);
    final headers = {'X-Company-Id': companyId.toString()};
    // Try path style first
    final tries = <String>[
      '/api/SysBranchUser/getbranchbycompanyid/$companyId',
      '/api/SysBranch/getbranchbycompanyid/$companyId',
      '/api/SysBranch/getbranchbycompanyid?companyId=$companyId',
    ];
    for (final path in tries) {
      final res = await client.get(path, headers: headers);
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        // Direct list
        if (body is List) {
          return body.whereType<Map>().map((e) => Branch.fromJson(Map<String, dynamic>.from(e))).toList();
        }
        // responseObject could be List or Map
        if (body is Map) {
          final ro = body['responseObject'] ?? body['ResponseObject'];
          if (ro is List) {
            return ro.whereType<Map>().map((e) => Branch.fromJson(Map<String, dynamic>.from(e))).toList();
          }
          if (ro is Map) {
            // Common keys that may hold the list
            final candidates = ['items', 'list', 'branches', 'sysBranch', 'data'];
            for (final k in candidates) {
              final v = ro[k];
              if (v is List) {
                return v.whereType<Map>().map((e) => Branch.fromJson(Map<String, dynamic>.from(e))).toList();
              }
            }
            // Fallback: any list value in responseObject
            for (final v in ro.values) {
              if (v is List) {
                return v.whereType<Map>().map((e) => Branch.fromJson(Map<String, dynamic>.from(e))).toList();
              }
            }
          }
          // Fallback: any list value in top-level map
          for (final v in body.values) {
            if (v is List) {
              return v.whereType<Map>().map((e) => Branch.fromJson(Map<String, dynamic>.from(e))).toList();
            }
          }
        }
      }
    }
    return [];
  }
}
