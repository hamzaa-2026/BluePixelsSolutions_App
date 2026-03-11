import 'package:flutter/material.dart';
import '../../../../ui/widgets/white_card.dart';

class MaintenanceSummaryCard extends StatelessWidget {
  final int open;
  final int inProgress;
  final int completed;
  const MaintenanceSummaryCard({super.key, required this.open, required this.inProgress, required this.completed});
  @override
  Widget build(BuildContext context) {
    return WhiteCard(
      child: Row(
        children: [
          Expanded(child: _pill('Open', '$open', Icons.report_problem, Colors.orange)),
          const SizedBox(width: 12),
          Expanded(child: _pill('In Progress', '$inProgress', Icons.construction, Colors.indigo)),
          const SizedBox(width: 12),
          Expanded(child: _pill('Completed', '$completed', Icons.check_circle, Colors.teal)),
        ],
      ),
    );
  }
  Widget _pill(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      constraints: const BoxConstraints(minWidth: 100, minHeight: 80),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(child: Icon(icon, color: color)),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(color: color), textAlign: TextAlign.center, softWrap: false, overflow: TextOverflow.fade),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
