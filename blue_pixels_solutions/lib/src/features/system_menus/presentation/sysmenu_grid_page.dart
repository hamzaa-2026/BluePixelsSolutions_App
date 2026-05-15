import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';

class SysMenuGridPage extends StatefulWidget {
  final String token;
  final int companyId;
  final int? branchId;

  const SysMenuGridPage({
    super.key,
    required this.token,
    required this.companyId,
    this.branchId,
  });

  @override
  State<SysMenuGridPage> createState() => _SysMenuGridPageState();
}

class _SysMenuGridPageState extends State<SysMenuGridPage> {
  bool _loading = false;
  String? _error;

  // Server-side state
  int _skip = 0;
  int _take = 20;
  int _totalCount = 0;

  String _search = '';
  String _sortSelector = 'createdDate';
  bool _sortDesc = true;

  List<Map<String, dynamic>> _rows = const [];
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Map<String, String> _headers() {
    return <String, String>{
      // Backend curl examples use accept: */* (some gateways/content negotiation behave differently).
      'Accept': '*/*',
      'Content-Type': 'application/json',
      if (widget.token.trim().isNotEmpty) 'Authorization': 'Bearer ${widget.token.trim()}',
      // Many endpoints rely on company context; include when available.
      'X-Company-Id': widget.companyId.toString(),
      // Important: your working curl call does NOT send X-Tenant-Id / X-Branch-Id.
      // Some environments reject unknown tenant/branch headers or treat them as required but invalid,
      // resulting in server-side 500s. Keep this request minimal to match curl.
    };
  }

  List<dynamic> _buildFilter() {
    final q = _search.trim();
    if (q.isEmpty) return <dynamic>[];

    // DevExtreme-style filter arrays. Backend typically accepts:
    // ["field", "contains", "value"] OR nested ORs.
    // We try to filter on common SysMenu fields.
    return <dynamic>[
      <dynamic>['menuName', 'contains', q],
      'or',
      <dynamic>['controllerName', 'contains', q],
      'or',
      <dynamic>['parentName', 'contains', q],
    ];
  }

  Map<String, dynamic> _buildBody() {
    return <String, dynamic>{
      'requireTotalCount': true,
      'requireGroupCount': false,
      'isCountQuery': false,
      'isSummaryQuery': false,
      'skip': _skip,
      'take': _take,
      'sort': <dynamic>[
        <String, dynamic>{
          'selector': _sortSelector,
          'desc': _sortDesc,
        }
      ],
      'group': <dynamic>[],
      'filter': _buildFilter(),
      'totalSummary': <dynamic>[],
      'groupSummary': <dynamic>[],
      'select': <dynamic>[],
      'preSelect': <dynamic>[],
      'remoteSelect': false,
      'remoteGrouping': false,
      'expandLinqSumType': false,
      'primaryKey': <dynamic>['id'],
      'defaultSort': 'id',
      'stringToLower': true,
      'paginateViaPrimaryKey': false,
      'sortByPrimaryKey': true,
      'allowAsyncOverSync': false,
    };
  }

  ({List<Map<String, dynamic>> rows, int total}) _parseResponse(dynamic decoded) {
    // Envelope shape (common across this backend):
    // { statusCode, responseMessage, responseType, responseObject: ... }
    dynamic root = decoded;
    if (root is Map) {
      root = root['responseObject'] ?? root['ResponseObject'] ?? root;
    }

    // Common DevExtreme server response shape: { data: [...], totalCount: n }
    if (root is Map) {
      final dynamic data = root['data'] ??
          root['Data'] ??
          root['items'] ??
          root['Items'] ??
          root['result'] ??
          root['Result'];
      final dynamic total = root['totalCount'] ?? root['TotalCount'] ?? root['count'] ?? root['Count'];
      final rows = (data is List ? data : const <dynamic>[])
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      final totalCount = (total is int) ? total : int.tryParse('$total') ?? rows.length;
      return (rows: rows, total: totalCount);
    }

    // Sometimes backend may return a raw list.
    if (root is List) {
      final rows = root.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
      return (rows: rows, total: rows.length);
    }

    return (rows: const <Map<String, dynamic>>[], total: 0);
  }

  Future<void> _load() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final uri = Uri.parse('${AppConfig.apiBaseUrl}/api/SysMenu/get');
      final reqBody = jsonEncode(_buildBody());
      // Debug: helps compare app request with curl when backend returns 500.
      debugPrint('[SysMenu/get] POST $uri');
      debugPrint('[SysMenu/get] token.len=${widget.token.trim().length}');
      debugPrint('[SysMenu/get] body=$reqBody');
      final res = await http
          .post(
            uri,
            headers: _headers(),
            body: reqBody,
          )
          .timeout(const Duration(seconds: 45));

      debugPrint('[SysMenu/get] status=${res.statusCode} body.len=${res.body.length}');
      if (res.statusCode != 200) {
        // Try to surface backend message (even on non-200) for faster diagnosis.
        String msg = 'SysMenu/get failed (HTTP ${res.statusCode}). bodyLen=${res.body.length}.';
        try {
          final dynamic decodedErr = jsonDecode(res.body);
          if (decodedErr is Map) {
            final m = decodedErr['responseMessage'] ??
                decodedErr['ResponseMessage'] ??
                decodedErr['message'] ??
                decodedErr['Message'];
            if (m is String && m.trim().isNotEmpty) {
              msg = '$msg ${m.trim()}';
            }
          }
        } catch (_) {
          // If body isn't JSON, show a short snippet.
          final body = res.body.trim();
          if (body.isNotEmpty) {
            final snippet = body.length > 300 ? '${body.substring(0, 300)}…' : body;
            msg = '$msg $snippet';
          } else {
            msg = '$msg (empty body)';
          }
        }
        throw Exception(msg);
      }

      final dynamic decoded = jsonDecode(res.body);
      // If backend returns a known envelope with a null responseObject, surface the message.
      if (decoded is Map) {
        final ro = decoded['responseObject'] ?? decoded['ResponseObject'];
        final msg = decoded['responseMessage'] ?? decoded['ResponseMessage'];
        if (ro == null && (msg is String) && msg.trim().isNotEmpty) {
          throw Exception(msg.trim());
        }
      }
      final parsed = _parseResponse(decoded);

      if (!mounted) return;
      setState(() {
        _rows = parsed.rows;
        _totalCount = parsed.total;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _setSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      setState(() {
        _search = value;
        _skip = 0;
      });
      _load();
    });
  }

  int get _pageIndex => (_skip ~/ _take) + 1;
  int get _pageCount => _take <= 0 ? 1 : ((_totalCount + _take - 1) ~/ _take).clamp(1, 1 << 20);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Column(
            children: [
              TextField(
                onChanged: _setSearch,
                decoration: InputDecoration(
                  hintText: 'Search (server-side)...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: AppColors.surfaceWhite,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.borderSubtle, width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.2),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _sortSelector,
                      items: const [
                        DropdownMenuItem(value: 'createdDate', child: Text('Sort: Created date')),
                        DropdownMenuItem(value: 'id', child: Text('Sort: Id')),
                        DropdownMenuItem(value: 'menuName', child: Text('Sort: Menu name')),
                        DropdownMenuItem(value: 'controllerName', child: Text('Sort: Controller')),
                      ],
                      onChanged: (v) {
                        if (v == null) return;
                        setState(() {
                          _sortSelector = v;
                          _skip = 0;
                        });
                        _load();
                      },
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.surfaceWhite,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: AppColors.borderSubtle, width: 1),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 108,
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        setState(() => _sortDesc = !_sortDesc);
                        _load();
                      },
                      icon: Icon(_sortDesc ? Icons.south_rounded : Icons.north_rounded),
                      label: Text(_sortDesc ? 'Desc' : 'Asc'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  DropdownButton<int>(
                    value: _take,
                    items: const [
                      DropdownMenuItem(value: 10, child: Text('10 / page')),
                      DropdownMenuItem(value: 20, child: Text('20 / page')),
                      DropdownMenuItem(value: 50, child: Text('50 / page')),
                    ],
                    onChanged: (v) {
                      if (v == null) return;
                      setState(() {
                        _take = v;
                        _skip = 0;
                      });
                      _load();
                    },
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _totalCount > 0 ? 'Total: $_totalCount' : 'Total: —',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.mutedText),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: _loading || _skip <= 0
                        ? null
                        : () {
                            setState(() => _skip = (_skip - _take).clamp(0, 1 << 30));
                            _load();
                          },
                    icon: const Icon(Icons.chevron_left_rounded),
                    tooltip: 'Previous page',
                  ),
                  Text(
                    '$_pageIndex / $_pageCount',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.mutedText),
                  ),
                  IconButton(
                    onPressed: _loading || (_skip + _take) >= _totalCount
                        ? null
                        : () {
                            setState(() => _skip = _skip + _take);
                            _load();
                          },
                    icon: const Icon(Icons.chevron_right_rounded),
                    tooltip: 'Next page',
                  ),
                  IconButton(
                    onPressed: _loading ? null : _load,
                    icon: const Icon(Icons.refresh_rounded),
                    tooltip: 'Reload',
                  ),
                ],
              ),
            ],
          ),
        ),
        const Divider(thickness: 0.5, color: AppColors.borderSubtle, height: 1),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.warningAmber),
                        ),
                      ),
                    )
                  : _rows.isEmpty
                      ? Center(
                          child: Text(
                            'No rows.',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.mutedText),
                          ),
                        )
                      : SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            columns: const [
                              DataColumn(label: Text('Id')),
                              DataColumn(label: Text('Menu Name')),
                              DataColumn(label: Text('Parent Id')),
                              DataColumn(label: Text('Controller')),
                              DataColumn(label: Text('Status')),
                            ],
                            rows: _rows.map((r) {
                              final id = r['id'] ?? r['Id'] ?? '';
                              final menuName = r['menuName'] ?? r['MenuName'] ?? '';
                              final parentId = r['parentId'] ?? r['ParentId'] ?? '';
                              final controller = r['controllerName'] ?? r['ControllerName'] ?? '';
                              final status = r['status'] ?? r['Status'] ?? '';
                              return DataRow(
                                cells: [
                                  DataCell(Text('$id')),
                                  DataCell(ConstrainedBox(
                                    constraints: const BoxConstraints(maxWidth: 280),
                                    child: Text('$menuName', overflow: TextOverflow.ellipsis),
                                  )),
                                  DataCell(Text('$parentId')),
                                  DataCell(ConstrainedBox(
                                    constraints: const BoxConstraints(maxWidth: 240),
                                    child: Text('$controller', overflow: TextOverflow.ellipsis),
                                  )),
                                  DataCell(Text('$status')),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
        ),
        const SizedBox(height: kSpaceSM),
      ],
    );
  }
}

