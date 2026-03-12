import 'package:flutter/material.dart';

class FooterBrand extends StatelessWidget {
  const FooterBrand({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Positioned(
      bottom: 16,
      right: 16,
      child: Text('© 2026. Developed by BLUE PIXELS SOLUTIONS FZE', style: theme.textTheme.labelSmall?.copyWith(color: Colors.white70)),
    );
  }
}
