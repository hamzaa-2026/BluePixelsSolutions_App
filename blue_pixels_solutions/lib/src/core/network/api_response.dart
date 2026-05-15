class ApiResponse {
  const ApiResponse._();

  static dynamic unwrap(dynamic decoded) {
    if (decoded is Map) {
      return decoded['ResponseObject'] ??
          decoded['responseObject'] ??
          decoded['Data'] ??
          decoded['data'] ??
          decoded['Items'] ??
          decoded['items'] ??
          decoded;
    }
    return decoded;
  }

  static List<Map<String, dynamic>> asMapList(dynamic decoded) {
    final obj = unwrap(decoded);
    if (obj is List) {
      return obj
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    if (obj is Map) {
      final items = obj['items'] ?? obj['Items'] ?? obj['data'] ?? obj['Data'];
      if (items is List) {
        return items
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
    }
    return const <Map<String, dynamic>>[];
  }

  static Map<String, dynamic> asMap(dynamic decoded) {
    final obj = unwrap(decoded);
    if (obj is Map) return Map<String, dynamic>.from(obj);
    return const <String, dynamic>{};
  }
}
