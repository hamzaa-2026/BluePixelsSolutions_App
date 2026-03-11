import 'package:flutter/material.dart';
import '../../ui/widgets/sky_app_bar.dart';
import '../../ui/widgets/white_card.dart';
import '../dashboard/presentation/widgets/demo_charts.dart';
import '../../ui/widgets/my_property_card.dart';

class HomeDashboardScreen extends StatelessWidget {
  const HomeDashboardScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SkyAppBar(title: 'Home'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: const [
                _StatCard(icon: Icons.timeline, title: 'Traffic', value: '20'),
                _StatCard(icon: Icons.sell, title: 'Sales', value: '\$907'),
                _StatCard(icon: Icons.mail_outline, title: 'Email', value: '12%'),
                _StatCard(icon: Icons.domain, title: 'Domains', value: '39'),
              ],
            ),
            const SizedBox(height: 12),
            const MyPropertyCard(),
            const SizedBox(height: 12),
            WhiteCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Sales Overview'),
                  const SizedBox(height: 8),
                  DemoAreaChart(points: const [2, 4, 7, 6, 9, 12, 10, 14, 13, 15]),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: const [
                Expanded(child: _MetricTile(icon: Icons.thumb_up, label: 'Likes', value: '365')),
                SizedBox(width: 12),
                Expanded(child: _MetricTile(icon: Icons.people_alt, label: 'Customers', value: '65')),
                SizedBox(width: 12),
                Expanded(child: _MetricTile(icon: Icons.group, label: 'Users', value: '2,055')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  const _StatCard({required this.icon, required this.title, required this.value});
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 170,
      child: WhiteCard(
        child: Row(
          children: [
            CircleAvatar(child: Icon(icon)),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 12)),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _MetricTile({required this.icon, required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return WhiteCard(
      child: Row(
        children: [
          CircleAvatar(child: Icon(icon)),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12)),
              Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}
