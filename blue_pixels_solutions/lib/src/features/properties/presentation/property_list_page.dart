import 'package:flutter/material.dart';
import '../../../ui/widgets/white_card.dart';
import '../data/property_api.dart';
import '../domain/property_models.dart';
import '../../../core/storage/app_storage.dart';
import 'property_details_page.dart';

class PropertyListPage extends StatefulWidget {
  const PropertyListPage({super.key});
  @override
  State<PropertyListPage> createState() => _PropertyListPageState();
}

class _PropertyListPageState extends State<PropertyListPage> {
  late Future<List<Property>> _future;
  @override
  void initState() {
    super.initState();
    _future = _load();
  }
  Future<List<Property>> _load() async {
    final cid = await AppStorage.getCompanyId() ?? 0;
    final api = PropertyApi();
    return api.list(companyId: cid);
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Properties')),
      body: FutureBuilder<List<Property>>(
        future: _future,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snap.data!;
          if (list.isEmpty) {
            return const Center(child: Text('No properties'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: list.length,
            separatorBuilder: (_, i) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final p = list[i];
              return WhiteCard(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.home_work)),
                  title: Text(p.title),
                  subtitle: Text('${p.type} • ${p.city} • ${p.status}'),
                  trailing: Text('\$${p.rent.toStringAsFixed(0)}'),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PropertyDetailsPage(id: p.id))),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
