import 'package:flutter/material.dart';
import '../../../../ui/widgets/white_card.dart';

class RentCollectionCard extends StatelessWidget {
  final double collected;
  final double expected;
  const RentCollectionCard({super.key, required this.collected, required this.expected});
  @override
  Widget build(BuildContext context) {
    final pct = expected == 0 ? 0 : (collected / expected) * 100;
    return WhiteCard(
      child: Row(
        children: [
          const CircleAvatar(child: Icon(Icons.payments)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Rent Collection'),
                const SizedBox(height: 4),
                Text('\$${collected.toStringAsFixed(0)} / \$${expected.toStringAsFixed(0)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                Text('${pct.toStringAsFixed(0)}%'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
