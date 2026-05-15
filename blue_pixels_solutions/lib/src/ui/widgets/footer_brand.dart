import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class FooterBrand extends StatelessWidget {
  const FooterBrand({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      '© 2026. Developed by BLUE PIXELS SOLUTIONS FZE',
      style: theme.textTheme.labelSmall?.copyWith(
        color: AppColors.cardBackground.withValues(alpha: 0.7),
      ),
      textAlign: TextAlign.center,
    );
  }
}
