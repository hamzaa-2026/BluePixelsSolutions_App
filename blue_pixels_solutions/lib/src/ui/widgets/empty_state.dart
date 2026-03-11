import 'package:flutter/material.dart';
import '../styles/palette.dart';

class EmptyState extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;
  final Widget? action;
  const EmptyState({super.key, required this.title, required this.message, this.icon = Icons.inbox, this.action});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: SkyPalette.accent.withValues(alpha: 0.15),
            child: Icon(icon, color: SkyPalette.accent, size: 32),
          ),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(message, style: TextStyle(color: Colors.grey.shade600)),
          if (action != null) ...[
            const SizedBox(height: 12),
            action!,
          ],
        ],
      ),
    );
  }
}
