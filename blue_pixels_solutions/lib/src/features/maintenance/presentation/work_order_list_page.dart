import 'package:flutter/material.dart';
import '../../../ui/widgets/white_card.dart';
import '../data/maintenance_api.dart';
import '../domain/maintenance_models.dart';
import '../../../core/storage/app_storage.dart';

class WorkOrderListPage extends StatefulWidget {
  const WorkOrderListPage({super.key});
  @override
  State<WorkOrderListPage> createState() => _WorkOrderListPageState();
}

class _WorkOrderListPageState extends State<WorkOrderListPage> {
  late Future<List<WorkOrder>> _future;
  @override
  void initState() {
    super.initState();
    _future = _load();
  }
  Future<List<WorkOrder>> _load() async {
    final cid = await AppStorage.getCompanyId() ?? 0;
    return MaintenanceApi().list(companyId: cid);
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Maintenance')),
      body: FutureBuilder<List<WorkOrder>>(
        future: _future,
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final list = snap.data!;
          if (list.isEmpty) return const Center(child: Text('No work orders'));
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: list.length,
            separatorBuilder: (_, i) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final w = list[i];
              return WhiteCard(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.build)),
                  title: Text(w.title),
                  subtitle: Text('${w.priority} • ${w.status}'),
                  trailing: const Icon(Icons.chevron_right),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
