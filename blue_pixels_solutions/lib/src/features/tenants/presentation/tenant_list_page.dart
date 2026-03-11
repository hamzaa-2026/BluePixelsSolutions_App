import 'package:flutter/material.dart';
import '../../../ui/widgets/white_card.dart';
import '../data/tenant_api.dart';
import '../domain/tenant_models.dart';
import '../../../core/storage/app_storage.dart';

class TenantListPage extends StatefulWidget {
  const TenantListPage({super.key});
  @override
  State<TenantListPage> createState() => _TenantListPageState();
}

class _TenantListPageState extends State<TenantListPage> {
  late Future<List<Tenant>> _future;
  @override
  void initState() {
    super.initState();
    _future = _load();
  }
  Future<List<Tenant>> _load() async {
    final cid = await AppStorage.getCompanyId() ?? 0;
    return TenantApi().list(companyId: cid);
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tenants')),
      body: FutureBuilder<List<Tenant>>(
        future: _future,
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final list = snap.data!;
          if (list.isEmpty) return const Center(child: Text('No tenants'));
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: list.length,
            separatorBuilder: (_, i) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final t = list[i];
              return WhiteCard(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(t.name),
                  subtitle: Text('${t.unit} • ${t.status}'),
                  trailing: Text('\$${t.balance.toStringAsFixed(0)}'),
                  onTap: () {},
                ),
              );
            },
          );
        },
      ),
    );
  }
}
