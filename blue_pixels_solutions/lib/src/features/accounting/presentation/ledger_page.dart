import 'package:flutter/material.dart';
import '../../../ui/widgets/white_card.dart';
import '../data/accounting_api.dart';
import '../domain/accounting_models.dart';
import '../../../core/storage/app_storage.dart';

class LedgerPage extends StatefulWidget {
  const LedgerPage({super.key});
  @override
  State<LedgerPage> createState() => _LedgerPageState();
}

class _LedgerPageState extends State<LedgerPage> {
  late Future<List<LedgerEntry>> _future;
  @override
  void initState() {
    super.initState();
    _future = _load();
  }
  Future<List<LedgerEntry>> _load() async {
    final cid = await AppStorage.getCompanyId() ?? 0;
    return AccountingApi().ledger(companyId: cid);
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ledger')),
      body: FutureBuilder<List<LedgerEntry>>(
        future: _future,
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final list = snap.data!;
          if (list.isEmpty) return const Center(child: Text('No entries'));
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: list.length,
            separatorBuilder: (_, i) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final e = list[i];
              return WhiteCard(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.receipt_long)),
                  title: Text(e.description),
                  subtitle: Text(e.date),
                  trailing: Text('\$${e.amount.toStringAsFixed(0)}'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
