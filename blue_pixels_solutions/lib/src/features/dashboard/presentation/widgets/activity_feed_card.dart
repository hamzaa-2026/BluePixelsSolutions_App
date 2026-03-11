import 'package:flutter/material.dart';
import '../../../../ui/widgets/white_card.dart';

class ActivityFeedCard extends StatelessWidget {
  final List<Map<String, String>> items;
  const ActivityFeedCard({super.key, required this.items});
  @override
  Widget build(BuildContext context) {
    return WhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Recent Activity'),
          const SizedBox(height: 8),
          for (final it in items) ListTile(leading: const Icon(Icons.timeline), title: Text(it['title'] ?? ''), subtitle: Text(it['time'] ?? '')),
        ],
      ),
    );
  }
}
