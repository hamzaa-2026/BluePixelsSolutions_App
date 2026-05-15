import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';

class SysMenuAsyncPage extends StatefulWidget {
  final String token;
  final int companyId;

  const SysMenuAsyncPage({
    super.key,
    required this.token,
    required this.companyId,
  });

  @override
  State<SysMenuAsyncPage> createState() => _SysMenuAsyncPageState();
}

class _SysMenuAsyncPageState extends State<SysMenuAsyncPage> {
  static const _cPrimary = Color(0xFF4F46E5);
  static const _cPrimary2 = Color(0xFF7C3AED);
  static const _cBg = Color(0xFFF8FAFC);

  bool _loading = false;
  String? _error;
  List<Map<String, dynamic>> _rows = const [];

  String _q = '';
  int _take = 20;
  int _skip = 0;
  String _sortSelector = 'createdDate';
  bool _sortDesc = true;

  Map<String, String> _headers() => <String, String>{
        'Accept': '*/*',
        if (widget.token.trim().isNotEmpty) 'Authorization': 'Bearer ${widget.token.trim()}',
      };

  Uri _buildUri() {
    final base = Uri.parse('${AppConfig.apiBaseUrl}/api/SysMenu/getasync/${widget.companyId}');
    // Server-side (when backend supports): skip/take/sort/filter as query params.
    // If backend ignores them, UI still works with client-side pagination.
    final qp = <String, String>{
      'skip': '$_skip',
      'take': '$_take',
      'sortSelector': _sortSelector,
      'sortDesc': _sortDesc ? 'true' : 'false',
      if (_q.trim().isNotEmpty) 'search': _q.trim(),
    };
    return base.replace(queryParameters: qp);
  }

  Future<void> _load() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final uri = _buildUri();
      final res = await http.get(uri, headers: _headers()).timeout(const Duration(seconds: 45));
      if (res.statusCode != 200) {
        throw Exception('SysMenu/getasync failed (HTTP ${res.statusCode}).');
      }

      final dynamic decoded = jsonDecode(res.body);
      dynamic obj = decoded;
      if (decoded is Map) {
        obj = decoded['responseObject'] ?? decoded['ResponseObject'] ?? decoded;
      }

      final list = (obj is List ? obj : const <dynamic>[])
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

      if (!mounted) return;
      setState(() => _rows = list);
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
    final total = _filtered.length;
    if (_take <= 0) return 1;
    final c = (total + _take - 1) ~/ _take;
    return c.clamp(1, 1 << 20);
  }

  List<Map<String, dynamic>> get _filtered {
    final q = _q.trim().toLowerCase();
    if (q.isEmpty) return _rows;
    bool match(Map<String, dynamic> r) {
      final menuName = (r['menuName'] ?? r['MenuName'] ?? '').toString().toLowerCase();
      final controller = (r['controllerName'] ?? r['ControllerName'] ?? '').toString().toLowerCase();
      final parentName = (r['parentName'] ?? r['ParentName'] ?? '').toString().toLowerCase();
      return menuName.contains(q) || controller.contains(q) || parentName.contains(q);
    }

    final out = _rows.where(match).toList();
    return out;
  }

  List<Map<String, dynamic>> get _paged {
    final src = _filtered;
    if (src.isEmpty) return const [];
    final start = _skip.clamp(0, src.length);
    final end = (_skip + _take).clamp(0, src.length);
    return src.sublist(start, end);
  }

  int? _idOf(Map<String, dynamic> r) {
    final v = r['id'] ?? r['Id'];
    if (v is int) return v;
    return int.tryParse('$v');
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
                color: Colors.black.withValues(alpha: 0.08),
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
              colors: [Colors.white.withValues(alpha: 0.22), Colors.white.withValues(alpha: 0.14)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: Colors.white24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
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
                style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _createRow() async {
    final controller = TextEditingController(text: const JsonEncoder.withIndent('  ').convert(<String, dynamic>{}));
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

      setLocal(() {
        saving = true;
        err = null;
      });
      try {
        final api = ApiClient(baseUrl: AppConfig.apiBaseUrl, token: widget.token.trim());
        final res = await api.post('/api/SysMenu', body: Map<String, dynamic>.from(decoded));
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
          title: const Text('Add Menu'),
          content: SizedBox(
            width: 520,
            child: TextField(
              controller: controller,
              maxLines: 14,
              decoration: InputDecoration(
                hintText: '{ }',
                errorText: err,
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

      setLocal(() {
        saving = true;
        err = null;
      });
      try {
        final api = ApiClient(baseUrl: AppConfig.apiBaseUrl, token: widget.token.trim());
        final res = await api.put('/api/SysMenu', body: Map<String, dynamic>.from(decoded));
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
          title: const Text('Edit SysMenu'),
          content: SizedBox(
            width: 520,
            child: TextField(
              controller: controller,
              maxLines: 14,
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
        content: Text('Delete SysMenu item #$id?'),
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
      final res = await api.delete('/api/SysMenu/$id');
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
    final total = _filtered.length;
    final rows = _paged;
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
              colors: [Colors.white, _cPrimary.withValues(alpha: 0.06)],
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
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 18,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: TextField(
                  onChanged: (v) => setState(() {
                    _q = v;
                    _skip = 0;
                  }),
                  decoration: const InputDecoration(
                    hintText: 'Search...',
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
        // divider handled by header container border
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
                          // Vertical scroll (DataTable can be tall).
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
                                    color: Colors.black.withValues(alpha: 0.06),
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
                                  dataRowMinHeight: 46,
                                  dataRowMaxHeight: 58,
                                  headingRowColor: WidgetStateProperty.all(const Color(0xFFF6F8FC)),
                                  headingTextStyle: headingStyle,
                                  dataTextStyle: cellStyle,
                                  border: TableBorder(
                                    horizontalInside: const BorderSide(color: AppColors.borderSubtle, width: 0.8),
                                    verticalInside: const BorderSide(color: AppColors.borderSubtle, width: 0.8),
                                  ),
                                  columns: const [
                                    DataColumn(label: Text('Id')),
                                    DataColumn(label: Text('Menu Name')),
                                    DataColumn(label: Text('Parent Id')),
                                    DataColumn(label: Text('Controller')),
                                    DataColumn(label: Text('App')),
                                    DataColumn(label: Text('Status')),
                                    DataColumn(label: Text('Actions')),
                                  ],
                                  rows: rows.asMap().entries.map((entry) {
                                    final idx = entry.key;
                                    final r = entry.value;
                                    final id = r['id'] ?? r['Id'] ?? '';
                                    final menuName = r['menuName'] ?? r['MenuName'] ?? '';
                                    final parentId = r['parentId'] ?? r['ParentId'] ?? '';
                                    final controller = r['controllerName'] ?? r['ControllerName'] ?? '';
                                    final appName = r['appName'] ?? r['AppName'] ?? '';
                                    final status = r['status'] ?? r['Status'] ?? '';
                                    final bg = (idx % 2 == 0) ? Colors.white : const Color(0xFFFBFCFF);
                                    return DataRow(
                                      color: WidgetStateProperty.all(bg),
                                      cells: [
                                        DataCell(Text('$id')),
                                        DataCell(
                                          ConstrainedBox(
                                            constraints: const BoxConstraints(maxWidth: 240, minWidth: 160),
                                            child: Text('$menuName', overflow: TextOverflow.ellipsis),
                                          ),
                                        ),
                                        DataCell(Text('$parentId')),
                                        DataCell(
                                          ConstrainedBox(
                                            constraints: const BoxConstraints(maxWidth: 200, minWidth: 120),
                                            child: Text('$controller', overflow: TextOverflow.ellipsis),
                                          ),
                                        ),
                                        DataCell(
                                          ConstrainedBox(
                                            constraints: const BoxConstraints(maxWidth: 220, minWidth: 140),
                                            child: Text('$appName', overflow: TextOverflow.ellipsis),
                                          ),
                                        ),
                                        DataCell(Text('$status')),
                                        DataCell(
                                          ConstrainedBox(
                                            constraints: const BoxConstraints(minWidth: 130),
                                            child: Wrap(
                                              spacing: 6,
                                              runSpacing: 6,
                                              children: [
                                                _actionSquare(
                                                  onTap: () => _showDetails(r),
                                                  icon: Icons.visibility_outlined,
                                                  color: const Color(0xFF2F80ED),
                                                  tooltip: 'Details',
                                                ),
                                                _actionSquare(
                                                  onTap: () => _editRow(r),
                                                  icon: Icons.edit_outlined,
                                                  color: const Color(0xFF27AE60),
                                                  tooltip: 'Edit',
                                                ),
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
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 18,
                  offset: const Offset(0, -8),
                ),
              ],
            ),
            child: LayoutBuilder(
              builder: (context, c) {
                final isNarrow = c.maxWidth < 360;
                final textStyle = Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.92));
                final totalText = Text(total > 0 ? 'Total: $total' : 'Total: —', style: textStyle);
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
                  onPressed: _loading || (_skip + _take) >= total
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

