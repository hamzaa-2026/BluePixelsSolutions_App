import 'package:flutter/material.dart';
import '../styles/palette.dart';

class SkyButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final double height;
  final double radius;
  const SkyButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.height = 48,
    this.radius = 14,
  });
  @override
  Widget build(BuildContext context) {
    final child = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, color: Colors.white),
          const SizedBox(width: 8),
        ],
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
      ],
    );
    return GestureDetector(
      onTap: onPressed,
      child: AbsorbPointer(
        absorbing: onPressed == null,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [SkyPalette.gradientStart, SkyPalette.gradientEnd]),
            borderRadius: BorderRadius.circular(radius),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 12, offset: const Offset(0, 6))],
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}
