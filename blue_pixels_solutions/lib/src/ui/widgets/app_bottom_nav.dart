import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class AppBottomNavItemData {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const AppBottomNavItemData({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });
}

class AppBottomNav extends StatelessWidget {
  final List<AppBottomNavItemData> items;
  final EdgeInsetsGeometry margin;

  const AppBottomNav({
    super.key,
    required this.items,
    this.margin = const EdgeInsets.fromLTRB(10, 0, 10, 10),
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        margin: margin,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.borderSubtle, width: 0.5),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A1D4ED8),
              blurRadius: 20,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: items
              .map(
                (item) => Expanded(
                  child: InkWell(
                    onTap: item.onTap,
                    borderRadius: BorderRadius.circular(14),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        gradient: item.selected
                            ? const LinearGradient(
                                colors: [AppColors.primaryBlue, AppColors.accent],
                              )
                            : null,
                        color: item.selected ? null : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: item.selected ? AppColors.primaryBlue : Colors.transparent,
                        ),
                        boxShadow: item.selected
                            ? const [
                                BoxShadow(
                                  color: Color(0x332563EB),
                                  blurRadius: 10,
                                  offset: Offset(0, 4),
                                ),
                              ]
                            : null,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            item.icon,
                            size: 20,
                            color: item.selected ? AppColors.cardBackground : AppColors.mutedText,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.label,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: item.selected ? AppColors.cardBackground : AppColors.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}
