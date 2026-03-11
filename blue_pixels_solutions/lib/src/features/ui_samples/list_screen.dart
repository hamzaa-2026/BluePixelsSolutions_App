import 'package:flutter/material.dart';
import '../../ui/widgets/sky_app_bar.dart';
import '../../ui/widgets/white_card.dart';

class ModernListScreen extends StatelessWidget {
  const ModernListScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final items = List.generate(12, (i) => {'title': 'Item ${i + 1}', 'subtitle': 'Details for item ${i + 1}'});
    return Scaffold(
      appBar: const SkyAppBar(title: 'List'),
      body: ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: items.length,
        separatorBuilder: (_, i) => const SizedBox(height: 12),
        itemBuilder: (_, i) {
          final it = items[i];
          return WhiteCard(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.folder)),
              title: Text(it['title']!),
              subtitle: Text(it['subtitle']!),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {},
            ),
          );
        },
      ),
    );
  }
}
