import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:templates_app/src/features/properties/domain/property.dart';
import 'package:templates_app/src/features/properties/domain/property_repository.dart';
import 'package:templates_app/src/features/properties/data/firebase_property_repository.dart';

final firestoreProvider = Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);
final propertyRepositoryProvider = Provider<PropertyRepository>((ref) => FirebasePropertyRepository(ref.watch(firestoreProvider)));
final propertiesProvider = StreamProvider.family<List<Property>, String>((ref, tenantId) => ref.watch(propertyRepositoryProvider).watchAll(tenantId: tenantId));

class PropertyListPage extends ConsumerWidget {
  final String tenantId;
  const PropertyListPage({super.key, required this.tenantId});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncProps = ref.watch(propertiesProvider(tenantId));
    return Scaffold(
      appBar: AppBar(title: const Text('Properties')),
      body: asyncProps.when(
        data: (list) => ListView.separated(
          itemCount: list.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (_, i) {
            final p = list[i];
            return ListTile(
              leading: const CircleAvatar(child: Icon(Icons.home_work)),
              title: Text(p.title),
              subtitle: Text('${p.city} • ${p.currency} ${p.totalPrice.toStringAsFixed(2)}'),
              trailing: Text(p.status),
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text(e.toString())),
      ),
    );
  }
}
