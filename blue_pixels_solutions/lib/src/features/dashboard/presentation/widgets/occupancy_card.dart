import 'package:flutter/material.dart';
import '../../../../ui/widgets/white_card.dart';

class OccupancyCard extends StatelessWidget {
  final double occupiedPct;
  const OccupancyCard({super.key, required this.occupiedPct});
  @override
  Widget build(BuildContext context) {
    return WhiteCard(
      child: Row(
        children: [
          const CircleAvatar(child: Icon(Icons.business)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Occupancy'),
                const SizedBox(height: 4),
                Text('${occupiedPct.toStringAsFixed(0)}%', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
