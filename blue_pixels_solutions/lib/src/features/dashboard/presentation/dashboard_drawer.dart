import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import 'dashboard_menu_leaf.dart';

/// Dashboard drawer that renders Finance modules dynamically.
///
/// This stays as a standalone widget file so `dashboard_page.dart` can focus on
/// page state + layout, while the drawer remains reusable and testable.
class DashboardDrawer extends StatelessWidget {
  final String companyName;
  final String branchName;
  final String? userName;
  final String? userEmail;
  final String? userProfileImagePath;
  final String? userProfileImageUrl;
  final Future<void> Function() onLogout;
  final VoidCallback onOpenApprovals;
  final Set<String> expandedIds;
  final ValueChanged<String> onToggleExpand;
  final List<MenuLeaf> menuLeaves;
  final bool menuLoading;
  final Future<void> Function(MenuLeaf leaf) onOpenLeaf;
  final Future<void> Function()? onReloadMenus;
  final Widget Function({
    required String? imageUrl,
    required String? imagePath,
    required double size,
  })
  profileAvatarBuilder;

  const DashboardDrawer({
    super.key,
    required this.companyName,
    required this.branchName,
    required this.userName,
    required this.userEmail,
    required this.userProfileImagePath,
    required this.userProfileImageUrl,
    required this.onLogout,
    required this.onOpenApprovals,
    required this.expandedIds,
    required this.onToggleExpand,
    required this.menuLeaves,
    required this.menuLoading,
    required this.onOpenLeaf,
    this.onReloadMenus,
    required this.profileAvatarBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final topLevel = menuLeaves.where((m) => m.parentId == 0).toList()
      ..sort(
        (a, b) => a.menuName.toLowerCase().compareTo(b.menuName.toLowerCase()),
      );
    final childrenByParent = <int, List<MenuLeaf>>{};
    for (final m in menuLeaves) {
      if (m.parentId == 0) continue;
      childrenByParent.putIfAbsent(m.parentId, () => []).add(m);
    }
    for (final entry in childrenByParent.entries) {
      entry.value.sort(
        (a, b) => a.menuName.toLowerCase().compareTo(b.menuName.toLowerCase()),
      );
    }

    return Drawer(
      backgroundColor: AppColors.surfaceWhite,
      child: Column(
        children: [
          _DrawerProfileHeader(
            companyName: companyName,
            branchName: branchName,
            userName: userName,
            userEmail: userEmail,
            userProfileImagePath: userProfileImagePath,
            userProfileImageUrl: userProfileImageUrl,
            onLogout: onLogout,
            profileAvatarBuilder: profileAvatarBuilder,
          ),
          const Divider(height: 1, color: AppColors.borderSubtle),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 10),
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 12, 20, 6),
                  child: Text(
                    '— Main',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.mutedText,
                    ),
                  ),
                ),
                _DrawerTile(
                  icon: Icons.fact_check_rounded,
                  label: 'Approvals',
                  onTap: onOpenApprovals,
                ),
                if (menuLoading)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Loading menus...',
                          style: TextStyle(
                            color: AppColors.mutedText,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  )
                else if (topLevel.isEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'No finance modules in this list.',
                          style: TextStyle(
                            color: AppColors.primaryDark,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'SetModuleSeries may be empty for this company/tenant, or nothing is assigned. See docs/next_steps_verification_checklist.md.',
                          style: TextStyle(
                            color: AppColors.mutedText,
                            fontSize: 12,
                            height: 1.35,
                          ),
                        ),
                        if (onReloadMenus != null) ...[
                          const SizedBox(height: 10),
                          TextButton.icon(
                            onPressed: menuLoading
                                ? null
                                : () async {
                                    await onReloadMenus!();
                                  },
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            label: const Text('Retry loading modules'),
                          ),
                        ],
                      ],
                    ),
                  )
                else
                  ...topLevel.map((m) {
                    final children =
                        childrenByParent[m.id] ?? const <MenuLeaf>[];
                    if (children.isEmpty) {
                      return _DrawerTile(
                        icon: Icons.grid_view_rounded,
                        label: m.menuName,
                        onTap: () => onOpenLeaf(m),
                      );
                    }
                    final expId = 'menu_${m.id}';
                    return _DrawerExpandable(
                      icon: Icons.grid_view_rounded,
                      label: m.menuName,
                      expanded: expandedIds.contains(expId),
                      onToggle: () => onToggleExpand(expId),
                      children: children
                          .map(
                            (c) => _DrawerSubItem(
                              label: c.menuName,
                              hasArrow: true,
                              onTap: () => onOpenLeaf(c),
                            ),
                          )
                          .toList(),
                    );
                  }),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerProfileHeader extends StatelessWidget {
  final String companyName;
  final String branchName;
  final String? userName;
  final String? userEmail;
  final String? userProfileImagePath;
  final String? userProfileImageUrl;
  final Future<void> Function() onLogout;
  final Widget Function({
    required String? imageUrl,
    required String? imagePath,
    required double size,
  })
  profileAvatarBuilder;

  const _DrawerProfileHeader({
    required this.companyName,
    required this.branchName,
    required this.userName,
    required this.userEmail,
    required this.userProfileImagePath,
    required this.userProfileImageUrl,
    required this.onLogout,
    required this.profileAvatarBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 48, 20, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primaryBlue, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: AppColors.cardBackground.withValues(alpha: 0.25),
            child: profileAvatarBuilder(
              imageUrl: userProfileImageUrl,
              imagePath: userProfileImagePath,
              size: 72,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            (userName == null || userName!.trim().isEmpty)
                ? 'User'
                : userName!.trim(),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.cardBackground,
            ),
          ),
          if (userEmail != null && userEmail!.trim().isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              userEmail!.trim(),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.cardBackground.withValues(alpha: 0.86),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: () {},
                icon: const Icon(
                  Icons.description_outlined,
                  size: 22,
                  color: AppColors.cardBackground,
                ),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(
                  Icons.mail_outline,
                  size: 22,
                  color: AppColors.cardBackground,
                ),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(
                  Icons.person_outline,
                  size: 22,
                  color: AppColors.cardBackground,
                ),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(
                  Icons.chat_bubble_outline,
                  size: 22,
                  color: AppColors.cardBackground,
                ),
              ),
              IconButton(
                onPressed: () async => onLogout(),
                icon: const Icon(
                  Icons.power_settings_new,
                  size: 22,
                  color: AppColors.cardBackground,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _DrawerTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, size: 20, color: AppColors.mutedText),
      title: Text(
        label,
        style: const TextStyle(
          fontSize: 14,
          color: AppColors.primaryDark,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        size: 20,
        color: AppColors.mutedText,
      ),
      onTap: onTap,
    );
  }
}

class _DrawerExpandable extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool expanded;
  final VoidCallback onToggle;
  final List<Widget> children;

  const _DrawerExpandable({
    required this.icon,
    required this.label,
    required this.expanded,
    required this.onToggle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          leading: Icon(
            icon,
            size: 20,
            color: expanded ? AppColors.primaryBlue : AppColors.mutedText,
          ),
          title: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: expanded ? AppColors.primaryBlue : AppColors.primaryDark,
            ),
          ),
          trailing: Icon(
            expanded ? Icons.keyboard_arrow_down : Icons.chevron_right,
            size: 22,
            color: expanded ? AppColors.primaryBlue : AppColors.mutedText,
          ),
          tileColor: expanded ? AppColors.surfaceWhite : null,
          onTap: onToggle,
        ),
        if (expanded) ...children,
      ],
    );
  }
}

class _DrawerSubItem extends StatelessWidget {
  final String label;
  final bool hasArrow;
  final VoidCallback onTap;

  const _DrawerSubItem({
    required this.label,
    this.hasArrow = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 52, right: 16, top: 2, bottom: 2),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Text(
          '–',
          style: TextStyle(color: AppColors.mutedText, fontSize: 14),
        ),
        title: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: hasArrow ? AppColors.primaryBlue : AppColors.primaryDark,
          ),
        ),
        trailing: hasArrow
            ? const Icon(
                Icons.chevron_right,
                size: 18,
                color: AppColors.primaryBlue,
              )
            : null,
        onTap: onTap,
      ),
    );
  }
}
