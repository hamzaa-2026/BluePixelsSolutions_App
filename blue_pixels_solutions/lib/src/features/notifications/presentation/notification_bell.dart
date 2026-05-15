import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../domain/notification_model.dart';
import 'notification_provider.dart';

class NotificationBell extends ConsumerStatefulWidget {
  const NotificationBell({super.key});

  @override
  ConsumerState<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends ConsumerState<NotificationBell>
    with SingleTickerProviderStateMixin {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _entry;
  late final AnimationController _shakeController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 460),
  );

  @override
  void initState() {
    super.initState();
    ref.listenManual<int>(unreadCountProvider, (previous, next) {
      if ((previous ?? 0) < next && next > 0) {
        _shakeController.forward(from: 0);
      }
    });
  }

  @override
  void dispose() {
    _entry?.remove();
    _shakeController.dispose();
    super.dispose();
  }

  void _togglePanel() {
    if (_entry != null) {
      _removePanel();
      return;
    }

    _entry = OverlayEntry(
      builder: (context) => Positioned.fill(
        child: Stack(
          children: [
            GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: _removePanel,
              child: const SizedBox.expand(),
            ),
            CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              targetAnchor: Alignment.bottomRight,
              followerAnchor: Alignment.topRight,
              offset: const Offset(0, 10),
              child: _NotificationDropdown(onDismiss: _removePanel),
            ),
          ],
        ),
      ),
    );
    Overlay.of(context).insert(_entry!);
  }

  void _removePanel() {
    _entry?.remove();
    _entry = null;
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = ref.watch(unreadCountProvider);
    final shake = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -0.08), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -0.08, end: 0.08), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 0.08, end: -0.04), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -0.04, end: 0.04), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 0.04, end: 0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeController, curve: Curves.easeOut));

    return CompositedTransformTarget(
      link: _layerLink,
      child: IconButton(
        tooltip: 'Notifications',
        onPressed: _togglePanel,
        icon: AnimatedBuilder(
          animation: shake,
          builder: (_, child) => Transform.rotate(
            angle: shake.value,
            child: child,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(Icons.notifications_none_rounded, color: AppColors.cardBackground),
              Positioned(
                right: -2,
                top: -2,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOutBack,
                  switchOutCurve: Curves.easeIn,
                  transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
                  child: unreadCount > 0
                      ? Container(
                          key: ValueKey<int>(unreadCount),
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                          constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                          decoration: BoxDecoration(
                            color: AppColors.warningAmber,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: AppColors.cardBackground, width: 1),
                          ),
                          child: Text(
                            unreadCount > 99 ? '99+' : '$unreadCount',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.cardBackground,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(key: ValueKey<String>('no_badge')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationDropdown extends ConsumerStatefulWidget {
  final VoidCallback onDismiss;

  const _NotificationDropdown({required this.onDismiss});

  @override
  ConsumerState<_NotificationDropdown> createState() => _NotificationDropdownState();
}

class _NotificationDropdownState extends ConsumerState<_NotificationDropdown>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  IconData _iconFor(NotificationType type) {
    switch (type) {
      case NotificationType.loginSuccess:
        return Icons.check_rounded;
      case NotificationType.alert:
        return Icons.warning_rounded;
      case NotificationType.system:
        return Icons.settings_rounded;
      case NotificationType.info:
        return Icons.info_outline_rounded;
    }
  }

  Color _colorFor(NotificationType type) {
    switch (type) {
      case NotificationType.loginSuccess:
        return AppColors.successGreen;
      case NotificationType.alert:
        return AppColors.warningAmber;
      case NotificationType.system:
        return AppColors.accent;
      case NotificationType.info:
        return AppColors.primaryBlue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifications = ref.watch(notificationProvider);
    return FadeTransition(
      opacity: CurvedAnimation(parent: _controller, curve: Curves.easeOut),
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, -0.08), end: Offset.zero)
            .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic)),
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: 320,
            constraints: const BoxConstraints(maxHeight: 360),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.borderSubtle, width: 0.6),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryDark.withValues(alpha: 0.12),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: notifications.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'No notifications yet',
                      style: TextStyle(color: AppColors.mutedText, fontSize: 13),
                    ),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemBuilder: (context, index) {
                      final n = notifications[index];
                      final color = _colorFor(n.type);
                      return InkWell(
                        onTap: () {
                          ref.read(notificationProvider.notifier).markRead(n.id);
                          widget.onDismiss();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          color: n.isRead ? AppColors.cardBackground : AppColors.surfaceWhite,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 14,
                                backgroundColor: color.withValues(alpha: 0.14),
                                child: Icon(_iconFor(n.type), color: color, size: 16),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      n.title,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: n.isRead ? FontWeight.w600 : FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      n.body,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 12, color: AppColors.mutedText),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    separatorBuilder: (_, __) => const Divider(height: 1, thickness: 0.5, color: AppColors.borderSubtle),
                    itemCount: notifications.length,
                  ),
          ),
        ),
      ),
    );
  }
}
