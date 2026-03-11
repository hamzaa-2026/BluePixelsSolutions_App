import 'package:flutter/material.dart';
import '../../../ui/widgets/white_card.dart';
import '../data/property_api.dart';
import '../domain/property_models.dart';

class PropertyDetailsPage extends StatefulWidget {
  final String id;
  const PropertyDetailsPage({super.key, required this.id});
  @override
  State<PropertyDetailsPage> createState() => _PropertyDetailsPageState();
}

class _PropertyDetailsPageState extends State<PropertyDetailsPage> {
  late Future<Property?> _future;
  @override
  void initState() {
    super.initState();
    _future = PropertyApi().getById(id: widget.id);
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Property Details')),
      body: FutureBuilder<Property?>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('Failed to load property: ${snap.error}'));
          }
          final data = snap.data ??
              Property(
                id: 'demo-1',
                title: 'Skyline Tower',
                type: 'Residential',
                city: 'Business Bay',
                status: 'Active',
                rent: 36400,
              );
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              WhiteCard(child: ListTile(title: Text(data.title), subtitle: Text('${data.type} • ${data.city}'))),
              const SizedBox(height: 12),
              WhiteCard(child: ListTile(title: const Text('Status'), trailing: Text(data.status))),
              const SizedBox(height: 12),
              WhiteCard(child: ListTile(title: const Text('Rent'), trailing: Text('\$${data.rent.toStringAsFixed(0)}'))),
            ],
          );
        },
      ),
    );
  }
}
