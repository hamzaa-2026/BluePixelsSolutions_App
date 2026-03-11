import 'package:flutter/material.dart';
import '../../ui/widgets/sky_app_bar.dart';
import '../../ui/widgets/white_card.dart';
import '../dashboard/presentation/widgets/demo_charts.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SkyAppBar(title: 'Analytics'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            WhiteCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Overview'),
                  const SizedBox(height: 8),
                  DemoLineChart(points: const [10, 12, 14, 18, 16, 20, 24, 23, 26, 30]),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Expanded(child: WhiteCard(child: DemoPieChart(values: [37, 22, 18, 12, 11]))),
                const SizedBox(width: 12),
                Expanded(child: WhiteCard(child: DemoBarChart(groups: const [[12, 8, 6], [10, 9, 7], [14, 11, 9]]))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
