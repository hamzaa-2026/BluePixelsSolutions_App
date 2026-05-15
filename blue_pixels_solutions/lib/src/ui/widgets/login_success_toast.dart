import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class LoginSuccessToast extends StatefulWidget {
  final String username;
  final VoidCallback? onFinished;

  const LoginSuccessToast({
    super.key,
    required this.username,
    this.onFinished,
  });

  @override
  State<LoginSuccessToast> createState() => _LoginSuccessToastState();
}

class _LoginSuccessToastState extends State<LoginSuccessToast>
    with TickerProviderStateMixin {
  static const Duration _slideDuration = Duration(milliseconds: 320);
  static const Duration _holdDuration = Duration(milliseconds: 2200);
  static const Duration _fadeDuration = Duration(milliseconds: 280);

  late final AnimationController _slideController = AnimationController(
    vsync: this,
    duration: _slideDuration,
  );
  late final AnimationController _fadeController = AnimationController(
    vsync: this,
    duration: _fadeDuration,
    value: 1,
  );
  late final Animation<Offset> _slideAnimation = Tween<Offset>(
    begin: const Offset(0, -80),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic));

  bool _drainProgress = false;

  @override
  void initState() {
    super.initState();
    _runSequence();
  }

  Future<void> _runSequence() async {
    await _slideController.forward();
    if (!mounted) return;

    Future.microtask(() {
      if (mounted) setState(() => _drainProgress = true);
    });

    await Future.delayed(_holdDuration);
    if (!mounted) return;
    await _fadeController.reverse();
    if (!mounted) return;
    widget.onFinished?.call();
  }

  @override
  void dispose() {
    _slideController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final width = mq.size.width - 32;

    return IgnorePointer(
      child: Material(
        color: Colors.transparent,
        child: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: FadeTransition(
                opacity: _fadeController,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: 64, maxWidth: width),
                    child: Container(
                      width: width,
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            child: Row(
                              children: [
                                Container(
                                  width: 4,
                                  margin: const EdgeInsets.symmetric(vertical: 12),
                                  decoration: BoxDecoration(
                                    color: AppColors.successGreen,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                CircleAvatar(
                                  radius: 18,
                                  backgroundColor: AppColors.successGreen.withValues(alpha: 0.12),
                                  child: const Icon(
                                    Icons.check_rounded,
                                    color: AppColors.successGreen,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Text(
                                        'Login successful',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Welcome back, ${widget.username}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.mutedText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ClipRRect(
                            borderRadius: const BorderRadius.only(
                              bottomLeft: Radius.circular(16),
                              bottomRight: Radius.circular(16),
                            ),
                            child: SizedBox(
                              width: double.infinity,
                              height: 3,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: AnimatedContainer(
                                  duration: _holdDuration,
                                  curve: Curves.linear,
                                  width: _drainProgress ? 0 : width,
                                  color: AppColors.successGreen.withValues(alpha: 0.5),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
