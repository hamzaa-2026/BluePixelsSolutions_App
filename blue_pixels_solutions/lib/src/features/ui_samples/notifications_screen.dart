import 'package:flutter/material.dart';
import '../../ui/widgets/sky_app_bar.dart';
import '../../ui/widgets/white_card.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final notifs = List.generate(
      10,
      (i) => {'title': 'New update #${i + 1}', 'time': 'Just now', 'icon': Icons.notifications},
    );
    return Scaffold(
      appBar: const SkyAppBar(title: 'Notifications'),
      body: ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: notifs.length,
        separatorBuilder: (_, i) => const SizedBox(height: 12),
        itemBuilder: (_, i) {
          final n = notifs[i];
          return WhiteCard(
            child: ListTile(
              leading: CircleAvatar(child: Icon(n['icon'] as IconData)),
              title: Text(n['title'] as String),
              subtitle: Text(n['time'] as String),
              trailing: const Icon(Icons.chevron_right),
            ),
          );
        },
      ),
    );
  }
}
