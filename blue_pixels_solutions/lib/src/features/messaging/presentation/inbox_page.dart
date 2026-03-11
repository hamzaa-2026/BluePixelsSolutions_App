import 'package:flutter/material.dart';
import '../../../ui/widgets/white_card.dart';
import '../data/messaging_api.dart';
import '../domain/message_models.dart';
import '../../../core/storage/app_storage.dart';

class InboxPage extends StatefulWidget {
  const InboxPage({super.key});
  @override
  State<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends State<InboxPage> {
  late Future<List<MessageThread>> _future;
  @override
  void initState() {
    super.initState();
    _future = _load();
  }
  Future<List<MessageThread>> _load() async {
    final cid = await AppStorage.getCompanyId() ?? 0;
    return MessagingApi().threads(companyId: cid);
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inbox')),
      body: FutureBuilder<List<MessageThread>>(
        future: _future,
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final list = snap.data!;
          if (list.isEmpty) return const Center(child: Text('No messages'));
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: list.length,
            separatorBuilder: (_, i) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final t = list[i];
              return WhiteCard(
                child: ListTile(
                  leading: CircleAvatar(child: Text('${t.unread}')),
                  title: Text(t.subject),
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
