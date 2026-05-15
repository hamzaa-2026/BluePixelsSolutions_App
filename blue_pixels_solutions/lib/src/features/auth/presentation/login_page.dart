// Login screen.
//
// Notes:
// - UI-only changes: keep authentication flow and API calls intact.
// - Shows a premium overlay toast on successful login.
// - Emits an in-app notification via Riverpod after login.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/auth_api.dart';
import '../domain/login_models.dart';
import 'company_select_page.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/storage/app_storage.dart';
import '../../dashboard/presentation/main_menu_page.dart';
import '../../notifications/domain/notification_model.dart';
import '../../notifications/presentation/notification_provider.dart';
import '../../../ui/widgets/footer_brand.dart';
import '../../../ui/widgets/login_success_toast.dart';
import 'forgot_password_page.dart';

class LoginPage extends ConsumerStatefulWidget {
  final String tenantId;
  const LoginPage({super.key, required this.tenantId});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _prefillUserName();
  }

  Future<void> _prefillUserName() async {
    final savedUser = await AppStorage.getUserName();
    if (savedUser != null && mounted) {
      setState(() {
        _email.text = savedUser;
      });
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      // Validate locally before calling the API.
      if (_email.text.trim().isEmpty || _password.text.isEmpty) {
        setState(() => _error = 'Username and password are required.');
        return;
      }
      final api = AuthApi(tenantId: widget.tenantId);
      final LoginResponse resp = await api.login(
        username: _email.text.trim(),
        password: _password.text,
      );
      // Persist session artifacts for auto-login (token + username).
      await AppStorage.saveToken(resp.token);
      await AppStorage.saveUserName(resp.userName);
      if (resp.userType.trim().isNotEmpty) {
        await AppStorage.saveUserType(resp.userType.trim());
      }
      if (resp.userId > 0) {
        await AppStorage.saveUserId(resp.userId);
      }
      if (resp.email.isNotEmpty) {
        await AppStorage.saveUserEmail(resp.email);
      }
      if (resp.groupedMenusList.isNotEmpty) {
        await AppStorage.saveGroupedMenusJson(
          jsonEncode(resp.groupedMenusList.map((g) => g.toJson()).toList()),
        );
      } else {
        await AppStorage.clearGroupedMenusJson();
      }
      if (!mounted) return;
      final username = resp.userName.trim().isNotEmpty
          ? resp.userName.trim()
          : _email.text.trim();
      ref
          .read(notificationProvider.notifier)
          .add(
            AppNotification(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              title: 'Login successful',
              body:
                  'Welcome back, $username! You are logged in to ${widget.tenantId}.',
              createdAt: DateTime.now(),
              isRead: false,
              type: NotificationType.loginSuccess,
            ),
          );
      final overlay = Overlay.of(context);
      final toastDone = Completer<void>();
      late final OverlayEntry entry;
      entry = OverlayEntry(
        builder: (_) => LoginSuccessToast(
          username: username,
          onFinished: () {
            if (!toastDone.isCompleted) toastDone.complete();
          },
        ),
      );
      overlay.insert(entry);
      await toastDone.future;
      entry.remove();
      if (!mounted) return;
      // New API can return menus in login response (admin, etc).
      // If no companies are provided, go straight to the main menu.
      if (resp.userCompanies.isEmpty) {
        await AppStorage.saveCustomerPortalSession(false);
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => MainMenuPage(
              companyName: resp.userType.trim().isNotEmpty
                  ? resp.userType.trim()
                  : 'Admin Portal',
              // Admin login has no branch context. Hide this line on the menu screen.
              branchName: '',
            ),
          ),
        );
        return;
      }
      // Otherwise, continue the existing company selection flow.
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) =>
              CompanySelectPage(tenantId: widget.tenantId, login: resp),
        ),
      );
    } catch (e) {
      // Show friendly error banner on failures (network/validation).
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  bool get _canSubmit =>
      !_loading && _email.text.trim().isNotEmpty && _password.text.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/login_bg.jpg',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stack) {
              return Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.primaryDark,
                      AppColors.primaryBlue,
                      AppColors.primaryDark,
                    ],
                  ),
                ),
              );
            },
          ),
          Container(color: AppColors.primaryDark.withValues(alpha: 0.55)),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 44,
                      backgroundColor: AppColors.cardBackground,
                      child: ClipOval(
                        child: Container(
                          color: AppColors.cardBackground,
                          alignment: Alignment.center,
                          child: ClipRect(
                            child: Align(
                              alignment: Alignment.center,
                              // Crop extra transparent padding inside the PNG.
                              widthFactor: 0.78,
                              heightFactor: 0.78,
                              child: Image.asset(
                                'assets/images/estatesuite_logo.png',
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stack) =>
                                    const Icon(
                                      Icons.apartment,
                                      size: 40,
                                      color: AppColors.primaryBlue,
                                    ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: kSpaceMD),
                    Text(
                      'Log in',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: AppColors.cardBackground,
                      ),
                    ),
                    const SizedBox(height: kSpaceMD),
                    if (_error != null)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: AppColors.warningAmber.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _error!,
                          style: const TextStyle(
                            color: AppColors.cardBackground,
                          ),
                        ),
                      ),
                    _PillTextField(
                      controller: _email,
                      hint: 'Enter User Name',
                      icon: Icons.person_outline,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 12),
                    _PillTextField(
                      controller: _password,
                      hint: 'Enter Password',
                      icon: Icons.lock_outline,
                      obscure: _obscure,
                      onToggleObscure: () =>
                          setState(() => _obscure = !_obscure),
                      keyboardType: TextInputType.visiblePassword,
                      enableSuggestions: false,
                      autocorrect: false,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) {
                        if (_canSubmit) _signIn();
                      },
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _loading
                            ? null
                            : () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ForgotPasswordPage(
                                      tenantId: widget.tenantId,
                                      initialEmail: _email.text.trim(),
                                    ),
                                  ),
                                );
                              },
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.cardBackground,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'Forgot password?',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.cardBackground.withValues(
                              alpha: 0.92,
                            ),
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                            decorationColor: AppColors.cardBackground
                                .withValues(alpha: 0.7),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _GradientButton(
                      label: _loading ? 'Signing in...' : 'Sign in',
                      onPressed: _canSubmit ? _signIn : null,
                    ),
                    const SizedBox(height: 20),
                    const FooterBrand(),
                  ],
                ),
              ),
            ),
          ),
          // Branding
          Positioned(
            top: 28,
            left: 16,
            child: SafeArea(
              child: Text(
                'ESTATESUITE',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: AppColors.cardBackground,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PillTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  final TextInputType? keyboardType;
  final VoidCallback? onToggleObscure;
  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final bool? enableSuggestions;
  final bool? autocorrect;
  const _PillTextField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.keyboardType,
    this.onToggleObscure,
    this.onChanged,
    this.textInputAction,
    this.onSubmitted,
    this.enableSuggestions,
    this.autocorrect,
  });
  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscure,
      onChanged: onChanged,
      textInputAction: textInputAction,
      onSubmitted: onSubmitted,
      enableSuggestions: enableSuggestions ?? true,
      autocorrect: autocorrect ?? true,
      style: const TextStyle(color: AppColors.cardBackground),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: AppColors.cardBackground.withValues(alpha: 0.9),
        ),
        filled: true,
        fillColor: AppColors.cardBackground.withValues(alpha: 0.15),
        prefixIcon: Icon(icon, color: AppColors.cardBackground),
        suffixIcon: onToggleObscure == null
            ? null
            : IconButton(
                onPressed: onToggleObscure,
                icon: Icon(
                  obscure ? Icons.visibility_off : Icons.visibility,
                  color: AppColors.cardBackground,
                ),
              ),
        suffixIconConstraints: const BoxConstraints(
          minWidth: 48,
          minHeight: 48,
        ),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 18,
          horizontal: kSpaceMD,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: AppColors.cardBackground.withValues(alpha: 0.6),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.primaryBlue,
            width: 1.2,
          ),
        ),
      ),
    );
  }
}

class _GradientButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  const _GradientButton({required this.label, this.onPressed});
  @override
  Widget build(BuildContext context) {
    final button = Container(
      height: 52,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryBlue, AppColors.accent],
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Center(
        child: Text(
          label,
          style: const TextStyle(
            color: AppColors.cardBackground,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
    // Disable button by absorbing taps when onPressed is null (loading/invalid).
    return GestureDetector(
      onTap: onPressed,
      child: AbsorbPointer(absorbing: onPressed == null, child: button),
    );
  }
}
