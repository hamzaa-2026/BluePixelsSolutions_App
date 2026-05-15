import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';

class SysRoleAsyncPage extends StatefulWidget {
  final String token;
  final int companyId;

  const SysRoleAsyncPage({
    super.key,
    required this.token,
    required this.companyId,
  });

  @override
  State<SysRoleAsyncPage> createState() => _SysRoleAsyncPageState();
}

class _SysRoleAsyncPageState extends State<SysRoleAsyncPage> {
  static const _cPrimary = Color(0xFF4F46E5);
  static const _cPrimary2 = Color(0xFF7C3AED);
  static const _cAccent = Color(0xFF10B981);
  static const _cBg = Color(0xFFF8FAFC);

  bool _loading = false;
  String? _error;
  List<Map<String, dynamic>> _rows = const [];
  int? _totalCount;

  String _q = '';
  int _take = 20;
  int _skip = 0;
  String _sortSelector = 'id';
  bool _sortDesc = false;

  Map<String, String> _headers() => <String, String>{
        'Accept': '*/*',
        if (widget.token.trim().isNotEmpty) 'Authorization': 'Bearer ${widget.token.trim()}',
      };

  Uri _buildUri() => Uri.parse('${AppConfig.apiBaseUrl}/api/SysRole/getbycompanyid/${widget.companyId}');

  Map<String, dynamic> _buildLoadOptions() {
    // DevExtreme-style load options (matches your curl pattern).
    final sort = <Map<String, dynamic>>[
      <String, dynamic>{'selector': _sortSelector, 'desc': _sortDesc},
    ];

    // Very common server convention: ["field", "contains", "value"].
    // If your backend expects a different filter shape, we can adjust quickly.
    final q = _q.trim();
    final filter = q.isEmpty ? <dynamic>[] : <dynamic>['roleName', 'contains', q];

    return <String, dynamic>{
      'requireTotalCount': true,
      'requireGroupCount': false,
      'isCountQuery': false,
      'isSummaryQuery': false,
      'skip': _skip,
      'take': _take,
      'sort': sort,
      'group': <dynamic>[],
      'filter': filter,
      'totalSummary': <dynamic>[],
      'groupSummary': <dynamic>[],
      'select': <dynamic>[],
      'preSelect': <dynamic>[],
      'remoteSelect': false,
      'remoteGrouping': false,
      'expandLinqSumType': false,
      'primaryKey': ['id'],
      'defaultSort': 'id',
      'stringToLower': true,
      'paginateViaPrimaryKey': false,
      'sortByPrimaryKey': true,
      'allowAsyncOverSync': true,
    };
  }

  Future<void> _load() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final uri = _buildUri();
      final res = await http
          .post(
            uri,
            headers: <String, String>{
              ..._headers(),
              'Content-Type': 'application/json',
            },
            body: jsonEncode(_buildLoadOptions()),
          )
          .timeout(const Duration(seconds: 45));

      if (res.statusCode != 200) {
        final body = res.body;
        final snippet = body.length > 300 ? '${body.substring(0, 300)}…' : body;
        throw Exception('SysRole/getbycompanyid failed (HTTP ${res.statusCode}). $snippet');
      }

      final dynamic decoded = jsonDecode(res.body);
      dynamic obj = decoded;
      if (decoded is Map) {
        obj = decoded['responseObject'] ?? decoded['ResponseObject'] ?? decoded;
      }

      // Supports either a plain list or a DevExtreme payload { data: [], totalCount: N }.
      List<Map<String, dynamic>> list = const [];
      int? totalCount;

      if (obj is List) {
        list = obj.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
      } else if (obj is Map) {
        final data = obj['data'] ?? obj['items'] ?? obj['Data'] ?? obj['Items'];
        final tc = obj['totalCount'] ?? obj['TotalCount'] ?? obj['total'] ?? obj['Total'];
        if (data is List) {
          list = data.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
        }
        if (tc is int) totalCount = tc;
        if (tc is String) totalCount = int.tryParse(tc);
      }

      if (!mounted) return;
      setState(() {
        _rows = list;
        _totalCount = totalCount;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  int get _pageIndex => (_skip ~/ _take) + 1;

  int get _pageCount {
    final total = _totalCount ?? 0;
    if (_take <= 0) return 1;
    if (total <= 0) return 1;
    final c = (total + _take - 1) ~/ _take;
    return c.clamp(1, 1 << 20);
  }

  int? _idOf(Map<String, dynamic> r) {
    final v = r['id'] ?? r['Id'];
    if (v is int) return v;
    return int.tryParse('$v');
  }

  bool _statusOf(Map<String, dynamic> r) {
    final v = r['status'] ?? r['Status'];
    if (v is bool) return v;
    final s = '$v'.trim().toLowerCase();
    return s == 'true' || s == '1' || s == 'active';
  }

  Widget _actionSquare({
    required VoidCallback? onTap,
    required IconData icon,
    required Color color,
    required String tooltip,
  }) {
    const size = 30.0;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          height: size,
          width: size,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(icon, size: 17, color: Colors.white),
        ),
      ),
    );
  }

  Widget _addFooterButton({required VoidCallback? onTap, required String label}) {
    return Tooltip(
      message: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.white.withOpacity(0.22), Colors.white.withOpacity(0.14)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: Colors.white24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.add_rounded, size: 18, color: Colors.white),
              const SizedBox(width: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _createRow() async {
    final roleNameCtrl = TextEditingController();
    bool status = true;
    String? err;
    bool saving = false;

    Future<void> submit(StateSetter setLocal) async {
      final roleName = roleNameCtrl.text.trim();
      if (roleName.isEmpty) {
        setLocal(() => err = 'Role name is required.');
        return;
      }

      final payload = <String, dynamic>{
        'id': 0,
        'roleName': roleName,
        'companyId': 1, // hardcoded as requested
        'status': status,
      };

      setLocal(() {
        saving = true;
        err = null;
      });
      try {
        final api = ApiClient(baseUrl: AppConfig.apiBaseUrl, token: widget.token.trim());
        final res = await api.post('/api/SysRole/add', body: payload);
        if (res.statusCode < 200 || res.statusCode >= 300) {
          throw Exception('Create failed: HTTP ${res.statusCode} ${res.body}');
        }
        if (!mounted) return;
        Navigator.of(context).pop();
        await _load();
      } catch (e) {
        setLocal(() => err = '$e');
      } finally {
        setLocal(() => saving = false);
      }
    }

    await showDialog<void>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: const Text('Add Role'),
          content: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 520,
              // Keep dialog usable on small screens/with keyboard.
              maxHeight: MediaQuery.of(context).size.height * 0.55,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: roleNameCtrl,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => saving ? null : submit(setLocal),
                    decoration: InputDecoration(
                      labelText: 'Role name',
                      hintText: 'e.g. StakeHolder-Employee',
                      errorText: err,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'CompanyId: 1',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.mutedText),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            value: status,
                            onChanged: saving
                                ? null
                                : (v) {
                                    setLocal(() => status = v ?? true);
                                  },
                          ),
                          const Text('Active'),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: saving ? null : () => Navigator.of(context).pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: saving ? null : () => submit(setLocal),
              child: saving
                  ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showDetails(Map<String, dynamic> row) async {
    final pretty = const JsonEncoder.withIndent('  ').convert(row);
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Details'),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(child: SelectableText(pretty)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')),
        ],
      ),
    );
  }

  Future<void> _editRow(Map<String, dynamic> row) async {
    final controller = TextEditingController(text: const JsonEncoder.withIndent('  ').convert(row));
    String? err;
    bool saving = false;

    Future<void> submit(StateSetter setLocal) async {
      dynamic decoded;
      try {
        decoded = jsonDecode(controller.text);
        if (decoded is! Map) throw const FormatException('JSON must be an object.');
      } catch (e) {
        setLocal(() => err = 'Invalid JSON: $e');
        return;
      }

      final id = _idOf(row) ?? _idOf(Map<String, dynamic>.from(decoded));
      if (id == null) {
        setLocal(() => err = 'Missing id; cannot update.');
        return;
      }

      setLocal(() {
        saving = true;
        err = null;
      });
      try {
        final api = ApiClient(baseUrl: AppConfig.apiBaseUrl, token: widget.token.trim());
        final payload = Map<String, dynamic>.from(decoded);
        payload['id'] = id; // ensure id is included in body as well
        final res = await api.post('/api/SysRole/update/$id', body: payload);
        if (res.statusCode < 200 || res.statusCode >= 300) {
          throw Exception('Update failed: HTTP ${res.statusCode} ${res.body}');
        }
        if (!mounted) return;
        Navigator.of(context).pop();
        await _load();
      } catch (e) {
        setLocal(() => err = '$e');
      } finally {
        setLocal(() => saving = false);
      }
    }

    await showDialog<void>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: const Text('Edit Role'),
          content: SizedBox(
            width: 520,
            child: TextField(
              controller: controller,
              maxLines: 12,
              decoration: InputDecoration(
                hintText: '{ }',
                errorText: err,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: saving ? null : () => submit(setLocal),
              child: saving
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteRow(Map<String, dynamic> row) async {
    final id = _idOf(row);
    if (id == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Missing id; cannot delete.')));
      return;
    }

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete'),
        content: Text('Delete Role #$id?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    try {
      final api = ApiClient(baseUrl: AppConfig.apiBaseUrl, token: widget.token.trim());
      final res = await api.delete('/api/SysRole/delete/$id');
      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw Exception('Delete failed: HTTP ${res.statusCode} ${res.body}');
      }
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final rows = _rows;
    final headingStyle = Theme.of(context).textTheme.labelLarge?.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w700,
        );
    final cellStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppColors.textPrimary,
          height: 1.2,
        );

    return Container(
      color: _cBg,
      child: Column(
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.white, _cPrimary.withOpacity(0.06)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            border: const Border(bottom: BorderSide(color: AppColors.borderSubtle, width: 0.8)),
          ),
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderSubtle),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 18,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: TextField(
                  onChanged: (v) => setState(() => _q = v),
                  onSubmitted: (_) {
                    setState(() => _skip = 0);
                    _load();
                  },
                  decoration: const InputDecoration(
                    hintText: 'Search role...',
                    prefixIcon: Icon(Icons.search_rounded),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  children: [
                    Center(
                      child: Text(
                        'CompanyId: ${widget.companyId}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.mutedText),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.borderSubtle),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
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
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.borderSubtle),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _sortSelector,
                          items: const [
                            DropdownMenuItem(value: 'id', child: Text('Sort: Id')),
                            DropdownMenuItem(value: 'roleName', child: Text('Sort: Role name')),
                            DropdownMenuItem(value: 'status', child: Text('Sort: Status')),
                          ],
                          onChanged: (v) {
                            if (v == null) return;
                            setState(() {
                              _sortSelector = v;
                              _skip = 0;
                            });
                            _load();
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.borderSubtle),
                      ),
                      child: IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: _loading
                            ? null
                            : () {
                                setState(() {
                                  _sortDesc = !_sortDesc;
                                  _skip = 0;
                                });
                                _load();
                              },
                        icon: Icon(_sortDesc ? Icons.south_rounded : Icons.north_rounded),
                        tooltip: _sortDesc ? 'Sort desc' : 'Sort asc',
                      ),
                    ),
                  ],
                ),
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
                  : rows.isEmpty
                      ? Center(
                          child: Text(
                            'No rows.',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.mutedText),
                          ),
                        )
                      : SingleChildScrollView(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Container(
                              margin: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.borderSubtle),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.06),
                                    blurRadius: 18,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: DataTable(
                                  columnSpacing: 18,
                                  horizontalMargin: 14,
                                  dividerThickness: 0.6,
                                  headingRowHeight: 46,
                                  dataRowMinHeight: 54,
                                  dataRowMaxHeight: 54,
                                  headingRowColor: MaterialStateProperty.all(const Color(0xFFF6F8FC)),
                                  headingTextStyle: headingStyle,
                                  dataTextStyle: cellStyle,
                                  border: const TableBorder(
                                    horizontalInside: BorderSide(color: AppColors.borderSubtle, width: 0.8),
                                    verticalInside: BorderSide(color: AppColors.borderSubtle, width: 0.8),
                                  ),
                                  columns: const [
                                    DataColumn(label: Text('Id')),
                                    DataColumn(label: Text('Role Name')),
                                    DataColumn(label: Text('Company')),
                                    DataColumn(label: Text('Status')),
                                    DataColumn(label: Text('Actions')),
                                  ],
                                  rows: rows.map((r) {
                                    final id = _idOf(r) ?? 0;
                                    final roleName = (r['roleName'] ?? r['RoleName'] ?? '').toString();
                                    final companyId = (r['companyId'] ?? r['CompanyId'] ?? '').toString();
                                    final isActive = _statusOf(r);
                                    final statusBg =
                                        isActive ? _cAccent.withOpacity(0.12) : const Color(0xFFEF4444).withOpacity(0.10);
                                    final statusFg = isActive ? _cAccent : const Color(0xFFEF4444);

                                    return DataRow(
                                      cells: [
                                        DataCell(Text('$id')),
                                        DataCell(
                                          ConstrainedBox(
                                            constraints: const BoxConstraints(minWidth: 180, maxWidth: 260),
                                            child: Text(roleName, overflow: TextOverflow.ellipsis),
                                          ),
                                        ),
                                        DataCell(Text('$companyId')),
                                        DataCell(
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                            decoration: BoxDecoration(
                                              color: statusBg,
                                              borderRadius: BorderRadius.circular(999),
                                              border: Border.all(color: statusFg.withOpacity(0.25)),
                                            ),
                                            child: Text(
                                              isActive ? '✅ Active' : '❌ Inactive',
                                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                    color: statusFg,
                                                    fontWeight: FontWeight.w900,
                                                  ),
                                            ),
                                          ),
                                        ),
                                        DataCell(
                                          ConstrainedBox(
                                            constraints: const BoxConstraints(minWidth: 120),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                _actionSquare(
                                                  onTap: () => _showDetails(r),
                                                  icon: Icons.visibility_outlined,
                                                  color: const Color(0xFF2F80ED),
                                                  tooltip: 'Details',
                                                ),
                                                const SizedBox(width: 6),
                                                _actionSquare(
                                                  onTap: () => _editRow(r),
                                                  icon: Icons.edit_outlined,
                                                  color: const Color(0xFF27AE60),
                                                  tooltip: 'Edit',
                                                ),
                                                const SizedBox(width: 6),
                                                _actionSquare(
                                                  onTap: () => _deleteRow(r),
                                                  icon: Icons.delete_outline_rounded,
                                                  color: const Color(0xFFEB5757),
                                                  tooltip: 'Delete',
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  }).toList(),
                                ),
                              ),
                            ),
                          ),
                        ),
        ),
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_cPrimary, _cPrimary2],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: const Border(top: BorderSide(color: Colors.white24, width: 0.8)),
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 18,
                  offset: const Offset(0, -8),
                ),
              ],
            ),
            child: LayoutBuilder(
              builder: (context, c) {
                final isNarrow = c.maxWidth < 360;
                final textStyle = Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white.withOpacity(0.92));
                final totalText =
                    Text(( _totalCount != null && _totalCount! > 0) ? 'Total: ${_totalCount!}' : 'Total: —', style: textStyle);
                final pageText = Text('$_pageIndex / $_pageCount', style: textStyle);

                final prevBtn = IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: _loading || _skip <= 0
                      ? null
                      : () {
                          setState(() => _skip = (_skip - _take).clamp(0, 1 << 30));
                          _load();
                        },
                  icon: const Icon(Icons.chevron_left_rounded, color: Colors.white),
                  tooltip: 'Previous page',
                );

                final nextBtn = IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: _loading || _totalCount == null || (_skip + _take) >= _totalCount!
                      ? null
                      : () {
                          setState(() => _skip = _skip + _take);
                          _load();
                        },
                  icon: const Icon(Icons.chevron_right_rounded, color: Colors.white),
                  tooltip: 'Next page',
                );

                final reloadBtn = IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: _loading ? null : _load,
                  icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                  tooltip: 'Reload',
                );

                final addBtn = _addFooterButton(onTap: _loading ? null : _createRow, label: 'Add');

                if (isNarrow) {
                  return Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      totalText,
                      pageText,
                      prevBtn,
                      nextBtn,
                      reloadBtn,
                      addBtn,
                    ],
                  );
                }

                return Row(
                  children: [
                    totalText,
                    const Spacer(),
                    prevBtn,
                    pageText,
                    nextBtn,
                    const SizedBox(width: 4),
                    reloadBtn,
                    const SizedBox(width: 8),
                    addBtn,
                  ],
                );
              },
            ),
          ),
        ),
      ],
    ),
    );
  }
}

