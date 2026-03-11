import 'package:flutter/material.dart';
import '../../ui/widgets/sky_app_bar.dart';
import '../../ui/widgets/white_card.dart';
import '../../ui/widgets/sky_button.dart';
import '../../ui/widgets/sky_text_field.dart';
import '../../ui/widgets/section_header.dart';
import '../../ui/widgets/empty_state.dart';

class StarterHomeScreen extends StatefulWidget {
  const StarterHomeScreen({super.key});
  @override
  State<StarterHomeScreen> createState() => _StarterHomeScreenState();
}

class _StarterHomeScreenState extends State<StarterHomeScreen> {
  final _search = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SkyAppBar(title: 'Home'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            WhiteCard(
              child: Column(
                children: [
                  const SectionHeader(title: 'Welcome', subtitle: 'Find anything quickly'),
                  const SizedBox(height: 12),
                  SkyTextField(controller: _search, hint: 'Search…', icon: Icons.search),
                  const SizedBox(height: 12),
                  Row(
                    children: const [
                      Expanded(child: _ActionTile(icon: Icons.home_work, label: 'Properties')),
                      SizedBox(width: 12),
                      Expanded(child: _ActionTile(icon: Icons.people, label: 'Tenants')),
                      SizedBox(width: 12),
                      Expanded(child: _ActionTile(icon: Icons.build, label: 'Maintenance')),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            WhiteCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: 'Recent Activity', subtitle: 'Latest updates'),
                  const SizedBox(height: 8),
                  const EmptyState(title: 'No activity', message: 'You will see updates here.', icon: Icons.timeline),
                  const SizedBox(height: 12),
                  SkyButton(label: 'Create Property', icon: Icons.add, onPressed: () {}),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  const _ActionTile({required this.icon, required this.label});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          CircleAvatar(child: Icon(icon)),
          const SizedBox(width: 10),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
