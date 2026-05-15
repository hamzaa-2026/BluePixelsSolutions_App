import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../system_menus/presentation/sysmenu_async_page.dart';
import '../../system_roles/presentation/sysrole_async_page.dart';

class MenuPage extends StatelessWidget {
  static const _cPrimary = Color(0xFF4F46E5);
  static const _cPrimary2 = Color(0xFF7C3AED);

  PreferredSizeWidget _premiumAppBar(String title) {
    return AppBar(
      title: Text(title),
      foregroundColor: Colors.white,
      backgroundColor: _cPrimary,
      elevation: 0,
      centerTitle: false,
      flexibleSpace: const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [_cPrimary, _cPrimary2],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
    );
  }

  final String title;
  final String controllerName;
  final int? companyId;
  final int? menuId;
  final bool canCreate;
  final bool canRead;
  final bool canUpdate;
  final bool canDelete;
  final String token;
  final int? branchId;
  const MenuPage({
    super.key,
    required this.title,
    required this.controllerName,
    this.companyId,
    this.menuId,
    required this.canCreate,
    required this.canRead,
    required this.canUpdate,
    required this.canDelete,
    required this.token,
    this.branchId,
  });

  @override
  Widget build(BuildContext context) {
    if (!canRead) {
      return Scaffold(
        appBar: _premiumAppBar(title),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.lock_outline, size: 64, color: Colors.grey),
                SizedBox(height: 12),
                Text('You do not have permission to view this section.'),
              ],
            ),
          ),
        ),
      );
    }

    // SysMenu admin screens use the async endpoint when that service is available.
    // Pagination/sorting/filtering are handled via query params (server-side when supported).
    if (controllerName.trim().toLowerCase() == 'sysmenu') {
      final effectiveCompanyId = (companyId == null || companyId! <= 0)
          ? 1
          : companyId!;
      return Scaffold(
        appBar: _premiumAppBar(title),
        body: SysMenuAsyncPage(token: token, companyId: effectiveCompanyId),
      );
    }

    // SysRole list by company (GET /api/SysRole/getbycompanyid/{companyId}).
    // Pagination/sorting/filtering are handled via query params (server-side when supported).
    if (controllerName.trim().toLowerCase() == 'sysrole') {
      final effectiveCompanyId = (companyId == null || companyId! <= 0)
          ? 1
          : companyId!;
      return Scaffold(
        appBar: _premiumAppBar(title),
        body: SysRoleAsyncPage(token: token, companyId: effectiveCompanyId),
      );
    }

    return Scaffold(
      appBar: _premiumAppBar(title),
      body: _MenuList(
        controllerName: controllerName,
        companyId: companyId,
        menuId: menuId,
        token: token,
        canRead: canRead,
        canCreate: canCreate,
        canUpdate: canUpdate,
        canDelete: canDelete,
        branchId: branchId,
      ),
      floatingActionButton: canCreate
          ? FloatingActionButton(
              onPressed: () async {
                await showDialog(
                  context: context,
                  builder: (_) => _EditDialog(
                    title: 'Create $title',
                    onSubmit: (map) => _create(controllerName, token, map),
                  ),
                );
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}

class _MenuList extends StatefulWidget {
  final String controllerName;
  final int? companyId;
  final int? menuId;
  final String token;
  final bool canCreate;
  final bool canRead;
  final bool canUpdate;
  final bool canDelete;
  final int? branchId;
  const _MenuList({
    required this.controllerName,
    required this.companyId,
    required this.menuId,
    required this.token,
    required this.canCreate,
    required this.canRead,
    required this.canUpdate,
    required this.canDelete,
    this.branchId,
  });
  @override
  State<_MenuList> createState() => _MenuListState();
}

class _MenuListState extends State<_MenuList> {
  late Future<_FetchResult> _future;
  @override
  void initState() {
    super.initState();
    _future = _fetch();
  }

  Future<_FetchResult> _fetch() async {
    // Preferred: fetch modules/submenus by menuId from Finance swagger.
    final headers = {
      'Accept': 'application/json',
      if (widget.token.isNotEmpty) 'Authorization': 'Bearer ${widget.token}',
      if (widget.branchId != null) 'X-Branch-Id': widget.branchId.toString(),
      // Most of your backend endpoints require tenant id; safe to include.
      'X-Tenant-Id': AppConfig.tenantId,
    };
    if (widget.companyId != null && widget.menuId != null) {
      final uri = Uri.parse(
        '${AppConfig.apiBaseUrl}/api/SetModuleSeries/getbymenuid/${widget.companyId}/${widget.menuId}',
      );
      final res = await http.get(uri, headers: headers);
      if (res.statusCode == 200) {
        final dynamic data = jsonDecode(res.body);
        if (data is Map) {
          // Common wrapper keys (varying casing across services).
          final dynamic wrapped =
              data['ResponseObject'] ?? data['responseObject'];
          final dynamic msg =
              data['ResponseMessage'] ?? data['responseMessage'];
          final dynamic type = data['ResponseType'] ?? data['responseType'];

          // Swagger currently returns: ResponseObject: null
          // Treat that as "no submenu configured" instead of breaking UI.
          if (wrapped == null) {
            return _FetchResult.ok(
              uri.toString(),
              const <Map<String, dynamic>>[],
              meta: <String, dynamic>{
                'ResponseType': type,
                'ResponseMessage': msg,
              },
            );
          }

          // If backend returns list/object, forward it.
          return _FetchResult.ok(
            uri.toString(),
            wrapped,
            meta: <String, dynamic>{
              'ResponseType': type,
              'ResponseMessage': msg,
            },
          );
        }
        return _FetchResult.ok(uri.toString(), data);
      }
      throw Exception('GET failed (HTTP ${res.statusCode}) for ${uri.path}');
    }

    if (widget.companyId != null && widget.companyId! > 0) {
      final uri = Uri.parse(
        '${AppConfig.apiBaseUrl}/api/${widget.controllerName}/getbycompanyid/${widget.companyId}',
      );
      final res = await http.post(
        uri,
        headers: headers,
        body: jsonEncode(<String, dynamic>{'skip': 0, 'take': 100}),
      );
      if (res.statusCode == 200) {
        final dynamic data = jsonDecode(res.body);
        if (data is Map) {
          final dynamic wrapped =
              data['ResponseObject'] ?? data['responseObject'];
          if (wrapped != null) {
            return _FetchResult.ok(uri.toString(), wrapped);
          }
        }
        return _FetchResult.ok(uri.toString(), data);
      }
    }

    final base = AppConfig.apiBaseUrl;
    final candidates = [
      Uri.parse('$base/api/${widget.controllerName}'),
      Uri.parse('$base/api/${widget.controllerName}/list'),
    ];
    http.Response? last;
    for (final uri in candidates) {
      final res = await http.get(uri, headers: headers);
      last = res;
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        return _FetchResult.ok(uri.toString(), data);
      }
    }
    throw Exception(
      'GET failed (${last?.statusCode ?? 'no response'}) for ${candidates.map((e) => e.path).join(', ')}',
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_FetchResult>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red),
                    const SizedBox(width: 8),
                    Expanded(child: Text(snap.error.toString())),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  widget.menuId != null
                      ? 'MenuId: ${widget.menuId}  CompanyId: ${widget.companyId}'
                      : 'Controller: ${widget.controllerName}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    Chip(
                      label: const Text('Create'),
                      backgroundColor: widget.canCreate
                          ? Colors.teal
                          : Colors.grey.shade400,
                      labelStyle: const TextStyle(color: Colors.white),
                    ),
                    Chip(
                      label: const Text('Read'),
                      backgroundColor: widget.canRead
                          ? Colors.teal
                          : Colors.grey.shade400,
                      labelStyle: const TextStyle(color: Colors.white),
                    ),
                    Chip(
                      label: const Text('Update'),
                      backgroundColor: widget.canUpdate
                          ? Colors.teal
                          : Colors.grey.shade400,
                      labelStyle: const TextStyle(color: Colors.white),
                    ),
                    Chip(
                      label: const Text('Delete'),
                      backgroundColor: widget.canDelete
                          ? Colors.teal
                          : Colors.grey.shade400,
                      labelStyle: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ],
            ),
          );
        }
        final data = snap.data!;
        final list = data.asList();
        if (list.isEmpty) {
          final msg = data.meta?['ResponseMessage']?.toString();
          final type = data.meta?['ResponseType']?.toString();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const SizedBox(height: 24),
              const Icon(Icons.menu_open_rounded, size: 56, color: Colors.grey),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  'No submenu configured for this menu.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if ((msg ?? '').trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    msg!.trim(),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
              ],
              if ((type ?? '').trim().isNotEmpty) ...[
                const SizedBox(height: 6),
                Center(
                  child: Text(
                    'ResponseType: ${type!.trim()}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Center(
                child: Text(
                  widget.menuId != null
                      ? 'CompanyId: ${widget.companyId}  MenuId: ${widget.menuId}'
                      : 'Controller: ${widget.controllerName}',
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: Colors.grey.shade600),
                ),
              ),
              const SizedBox(height: 10),
              Center(
                child: Text(
                  'API: ${data.url}',
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: Colors.grey.shade600),
                ),
              ),
              const SizedBox(height: 18),
              Center(
                child: OutlinedButton.icon(
                  onPressed: () => setState(() => _future = _fetch()),
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Reload'),
                ),
              ),
            ],
          );
        }
        return RefreshIndicator(
          onRefresh: () async => setState(() => _future = _fetch()),
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final item = list[i];
              final title =
                  item['name'] ??
                  item['title'] ??
                  item['menuName'] ??
                  item['id']?.toString() ??
                  'Item $i';
              final subtitle =
                  item['description'] ??
                  item['controllerName'] ??
                  item['status']?.toString() ??
                  '';
              return Card(
                elevation: 2,
                child: ListTile(
                  title: Text('$title'),
                  subtitle: subtitle.toString().isEmpty
                      ? null
                      : Text('$subtitle'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.canUpdate)
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () async {
                            await showDialog(
                              context: context,
                              builder: (_) => _EditDialog(
                                title: 'Edit',
                                initial: item,
                                onSubmit: (map) => _update(
                                  widget.controllerName,
                                  widget.token,
                                  map,
                                ),
                              ),
                            );
                            setState(() => _future = _fetch());
                          },
                        ),
                      if (widget.canDelete)
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            await _delete(
                              widget.controllerName,
                              widget.token,
                              item,
                            );
                            setState(() => _future = _fetch());
                          },
                        ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                  onTap: () async {
                    await showDialog(
                      context: context,
                      builder: (_) => _DetailDialog(obj: item),
                    );
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _FetchResult {
  final String url;
  final dynamic data;
  final Map<String, dynamic>? meta;
  _FetchResult.ok(this.url, this.data, {this.meta});
  List<Map<String, dynamic>> asList() {
    if (data is List) {
      return (data as List)
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    if (data is Map && (data as Map).containsKey('items')) {
      final items = (data as Map)['items'];
      if (items is List) {
        return items
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
    }
    return [];
  }
}

Future<void> _create(
  String controller,
  String token,
  Map<String, dynamic> payload,
) async {
  final api = ApiClient(baseUrl: AppConfig.apiBaseUrl, token: token);
  final res = await api.post('/api/$controller', body: payload);
  if (res.statusCode < 200 || res.statusCode >= 300) {
    throw Exception('Create failed: HTTP ${res.statusCode} ${res.body}');
  }
}

Future<void> _update(
  String controller,
  String token,
  Map<String, dynamic> payload,
) async {
  final api = ApiClient(baseUrl: AppConfig.apiBaseUrl, token: token);
  final res = await api.put('/api/$controller', body: payload);
  if (res.statusCode < 200 || res.statusCode >= 300) {
    throw Exception('Update failed: HTTP ${res.statusCode} ${res.body}');
  }
}

Future<void> _delete(
  String controller,
  String token,
  Map<String, dynamic> item,
) async {
  final api = ApiClient(baseUrl: AppConfig.apiBaseUrl, token: token);
  final id = item['id'] ?? item['Id'] ?? item['_id'];
  if (id != null) {
    final res = await api.delete('/api/$controller/$id');
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Delete failed: HTTP ${res.statusCode} ${res.body}');
    }
  } else {
    final res = await api.delete('/api/$controller', body: item);
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Delete failed: HTTP ${res.statusCode} ${res.body}');
    }
  }
}

class _EditDialog extends StatefulWidget {
  final String title;
  final Map<String, dynamic>? initial;
  final Future<void> Function(Map<String, dynamic> map) onSubmit;
  const _EditDialog({
    required this.title,
    this.initial,
    required this.onSubmit,
  });
  @override
  State<_EditDialog> createState() => _EditDialogState();
}

class _EditDialogState extends State<_EditDialog> {
  late TextEditingController _ctrl;
  bool _loading = false;
  String? _err;
  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(
      text: const JsonEncoder.withIndent('  ').convert(widget.initial ?? {}),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _ctrl,
              maxLines: 12,
              decoration: InputDecoration(hintText: '{ }', errorText: _err),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _loading ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _loading
              ? null
              : () async {
                  try {
                    setState(() {
                      _loading = true;
                      _err = null;
                    });
                    final map = jsonDecode(_ctrl.text) as Map<String, dynamic>;
                    await widget.onSubmit(map);
                    if (context.mounted) Navigator.pop(context);
                  } catch (e) {
                    setState(() => _err = e.toString());
                  } finally {
                    if (mounted) setState(() => _loading = false);
                  }
                },
          child: const Text('Submit'),
        ),
      ],
    );
  }
}

class _DetailDialog extends StatelessWidget {
  final Map<String, dynamic> obj;
  const _DetailDialog({required this.obj});
  @override
  Widget build(BuildContext context) {
    final pretty = const JsonEncoder.withIndent('  ').convert(obj);
    return AlertDialog(
      title: const Text('Details'),
      content: SingleChildScrollView(child: SelectableText(pretty)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
