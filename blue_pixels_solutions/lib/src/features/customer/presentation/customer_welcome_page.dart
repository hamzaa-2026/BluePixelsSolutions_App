import 'package:flutter/material.dart';
import '../../../core/storage/app_storage.dart';
import '../../dashboard/presentation/widgets/demo_charts.dart';
import '../../../ui/widgets/my_property_card.dart';

class CustomerWelcomePage extends StatelessWidget {
  final String userName;
  final int companyId;
  final int branchId;
  final String branchName;
  const CustomerWelcomePage({
    super.key,
    required this.userName,
    required this.companyId,
    required this.branchId,
    required this.branchName,
  });

  static Future<CustomerWelcomePage> fromStorage({required String userName, required int companyId}) async {
    final id = await AppStorage.getBranchId() ?? 0;
    final name = await AppStorage.getBranchName() ?? 'Branch';
    return CustomerWelcomePage(userName: userName, companyId: companyId, branchId: id, branchName: name);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('Welcome • $branchName'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF4FC3F7), Color(0xFF00BCD4)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Builder(builder: (context) {
              final w = MediaQuery.of(context).size.width;
              final cols = w >= 380 ? 2 : 1;
              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: cols,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 2.6,
                children: const [
                  _StatCard(title: 'Traffic', value: '20', subtitle: 'Visits this month', color: Colors.indigo),
                  _StatCard(title: 'Sales', value: '\$907', subtitle: 'This week', color: Colors.cyan),
                  _StatCard(title: 'Email', value: '12%', subtitle: 'Campaign opened', color: Colors.deepPurple),
                  _StatCard(title: 'Domains', value: '39', subtitle: 'Registered', color: Colors.orange),
                ],
              );
            }),
            const SizedBox(height: 12),
            MyPropertyCard(onViewAll: () {}),
            const SizedBox(height: 12),
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Sales Report'),
                    const SizedBox(height: 8),
                    DemoAreaChart(points: const [2, 4, 7, 6, 9, 12, 10, 14, 13, 15]),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Builder(builder: (context) {
              final w = MediaQuery.of(context).size.width;
              final cols = w >= 420 ? 2 : 1;
              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: cols,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 3.2,
                children: const [
                  _InfoCard(title: 'Retention Rate', value: '82%', icon: Icons.emoji_people),
                  _InfoCard(title: 'Product Running', value: '73%', icon: Icons.speed),
                  _InfoCard(title: 'Total Revenue', value: '\$4,110', icon: Icons.payments),
                ],
              );
            }),
            const SizedBox(height: 12),
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Browser Usage'),
                    const SizedBox(height: 8),
                    DemoPieChart(values: const [37, 22, 18, 12, 11]),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Products List'),
                    const SizedBox(height: 8),
                    const Divider(),
                    for (final p in const [
                      ['E-commerce Website', 'Design'],
                      ['CRM Landing', 'Marketing'],
                      ['Flight Booking', 'Travel'],
                      ['Invoice App', 'Finance'],
                    ])
                      ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.shopping_bag)),
                        title: Text(p[0]),
                        subtitle: Text(p[1]),
                        trailing: const Icon(Icons.chevron_right),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [Color(0xFFEF6C00), Color(0xFFFF9800)], begin: Alignment.centerLeft, end: Alignment.centerRight),
                  borderRadius: BorderRadius.all(Radius.circular(16)),
                ),
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('New York', style: theme.textTheme.titleMedium?.copyWith(color: Colors.white)),
                        const SizedBox(height: 4),
                        const Text('Sunny', style: TextStyle(color: Colors.white70)),
                      ],
                    ),
                    const Spacer(),
                    const Text('34°', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Row(
                      children: const [
                        Expanded(child: _MetricTile(icon: Icons.thumb_up, label: 'Likes', value: '365')),
                        Expanded(child: _MetricTile(icon: Icons.people_alt, label: 'Customers', value: '65')),
                        Expanded(child: _MetricTile(icon: Icons.group, label: 'Users', value: '2,055')),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DemoLineChart(points: const [10, 12, 14, 18, 16, 20, 24, 23, 26, 30]),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final Color color;
  const _StatCard({required this.title, required this.value, required this.subtitle, required this.color});
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      child: Card(
        elevation: 3,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(color: color)),
              const SizedBox(height: 6),
              Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(subtitle, style: const TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  const _InfoCard({required this.title, required this.value, required this.icon});
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      child: Card(
        elevation: 3,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CircleAvatar(child: Icon(icon)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),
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
    return Row(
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
    );
  }
}
