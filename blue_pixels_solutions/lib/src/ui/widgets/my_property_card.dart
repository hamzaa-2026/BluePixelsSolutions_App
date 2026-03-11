import 'package:flutter/material.dart';
import '../styles/palette.dart';
import 'white_card.dart';

class MyPropertyCard extends StatelessWidget {
  final int available;
  final int sold;
  final int rented;
  final VoidCallback? onViewAll;
  const MyPropertyCard({
    super.key,
    this.available = 18,
    this.sold = 12,
    this.rented = 9,
    this.onViewAll,
  });
  @override
  Widget build(BuildContext context) {
    return WhiteCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.home_work, color: SkyPalette.accent),
              const SizedBox(width: 8),
              const Text('My Property', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const Spacer(),
              TextButton(
                onPressed: onViewAll,
                style: TextButton.styleFrom(foregroundColor: SkyPalette.accent),
                child: const Text('View All'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _pill(icon: Icons.check_circle, label: 'Available', value: '$available', color: Colors.teal),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _pill(icon: Icons.sell_outlined, label: 'Sold', value: '$sold', color: Colors.indigo),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _pill(icon: Icons.key, label: 'Rented', value: '$rented', color: Colors.orange),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _pill({required IconData icon, required String label, required String value, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          CircleAvatar(backgroundColor: color.withValues(alpha: 0.15), child: Icon(icon, color: color)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(color: color)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
