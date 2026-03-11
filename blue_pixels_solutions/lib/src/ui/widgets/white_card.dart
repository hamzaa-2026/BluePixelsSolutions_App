import 'package:flutter/material.dart';
import '../styles/palette.dart';

class WhiteCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double elevation;
  const WhiteCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.margin,
    this.elevation = 3,
  });
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: elevation,
      color: SkyPalette.cardBg,
      margin: margin,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(padding: padding, child: child),
    );
  }
}
