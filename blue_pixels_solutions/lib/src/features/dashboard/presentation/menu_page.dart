import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/network/api_client.dart';

class MenuPage extends StatelessWidget {
  final String title;
  final String controllerName;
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
        appBar: AppBar(title: Text(title)),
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
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: _MenuList(
        controllerName: controllerName,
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
  final String token;
  final bool canCreate;
  final bool canRead;
  final bool canUpdate;
  final bool canDelete;
  final int? branchId;
  const _MenuList({
    required this.controllerName,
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
    final base = 'http://91.208.122.133:8081';
    final candidates = [
      Uri.parse('$base/api/${widget.controllerName}'),
      Uri.parse('$base/api/${widget.controllerName}/list'),
    ];
    final headers = {
      'Accept': 'application/json',
      if (widget.token.isNotEmpty) 'Authorization': 'Bearer ${widget.token}',
      if (widget.branchId != null) 'X-Branch-Id': widget.branchId.toString(),
    };
    http.Response? last;
    for (final uri in candidates) {
      final res = await http.get(uri, headers: headers);
      last = res;
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        return _FetchResult.ok(uri.toString(), data);
      }
    }
    throw Exception('GET failed (${last?.statusCode ?? 'no response'}) for ${candidates.map((e) => e.path).join(', ')}');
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
                Text('Controller: ${widget.controllerName}', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(spacing: 8, children: [
                  Chip(label: const Text('Create'), backgroundColor: widget.canCreate ? Colors.teal : Colors.grey.shade400, labelStyle: const TextStyle(color: Colors.white)),
                  Chip(label: const Text('Read'), backgroundColor: widget.canRead ? Colors.teal : Colors.grey.shade400, labelStyle: const TextStyle(color: Colors.white)),
                  Chip(label: const Text('Update'), backgroundColor: widget.canUpdate ? Colors.teal : Colors.grey.shade400, labelStyle: const TextStyle(color: Colors.white)),
                  Chip(label: const Text('Delete'), backgroundColor: widget.canDelete ? Colors.teal : Colors.grey.shade400, labelStyle: const TextStyle(color: Colors.white)),
                ]),
              ],
            ),
          );
        }
        final data = snap.data!;
        final list = data.asList();
        return RefreshIndicator(
          onRefresh: () async => setState(() => _future = _fetch()),
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final item = list[i];
              final title = item['name'] ?? item['title'] ?? item['menuName'] ?? item['id']?.toString() ?? 'Item $i';
              final subtitle = item['description'] ?? item['controllerName'] ?? item['status']?.toString() ?? '';
              return Card(
                elevation: 2,
                child: ListTile(
                  title: Text('$title'),
                  subtitle: subtitle.toString().isEmpty ? null : Text('$subtitle'),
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
                                onSubmit: (map) => _update(widget.controllerName, widget.token, map),
                              ),
                            );
                            setState(() => _future = _fetch());
                          },
                        ),
                      if (widget.canDelete)
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            await _delete(widget.controllerName, widget.token, item);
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
  _FetchResult.ok(this.url, this.data);
  List<Map<String, dynamic>> asList() {
    if (data is List) {
      return (data as List).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    }
    if (data is Map && (data as Map).containsKey('items')) {
      final items = (data as Map)['items'];
      if (items is List) {
        return items.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
      }
    }
    return [];
  }
}

Future<void> _create(String controller, String token, Map<String, dynamic> payload) async {
  final api = ApiClient(baseUrl: 'http://91.208.122.133:8081', token: token);
  final res = await api.post('/api/$controller', body: payload);
  if (res.statusCode < 200 || res.statusCode >= 300) {
    throw Exception('Create failed: HTTP ${res.statusCode} ${res.body}');
  }
}

Future<void> _update(String controller, String token, Map<String, dynamic> payload) async {
  final api = ApiClient(baseUrl: 'http://91.208.122.133:8081', token: token);
  final res = await api.put('/api/$controller', body: payload);
  if (res.statusCode < 200 || res.statusCode >= 300) {
    throw Exception('Update failed: HTTP ${res.statusCode} ${res.body}');
  }
}

Future<void> _delete(String controller, String token, Map<String, dynamic> item) async {
  final api = ApiClient(baseUrl: 'http://91.208.122.133:8081', token: token);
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
  const _EditDialog({required this.title, this.initial, required this.onSubmit});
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
    _ctrl = TextEditingController(text: const JsonEncoder.withIndent('  ').convert(widget.initial ?? {}));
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
              decoration: InputDecoration(
                hintText: '{ }',
                errorText: _err,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: _loading ? null : () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: _loading ? null : () async {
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
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
    );
  }
}
