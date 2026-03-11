import 'package:flutter/material.dart';
import '../data/auth_api.dart';
import '../domain/login_models.dart';
import 'company_select_page.dart';
import '../../../core/storage/app_storage.dart';

class LoginPage extends StatefulWidget {
  final String tenantId;
  const LoginPage({super.key, required this.tenantId});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;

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
      final api = AuthApi();
      final LoginResponse resp = await api.login(
        username: _email.text.trim(),
        password: _password.text,
      );
      await AppStorage.saveToken(resp.token);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => CompanySelectPage(login: resp),
        ),
      );
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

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
                    colors: [Color(0xFF0f172a), Color(0xFF1f2937), Color(0xFF111827)],
                  ),
                ),
              );
            },
          ),
          Container(color: Colors.black.withValues(alpha: 0.45)),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 38,
                      backgroundColor: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Image.asset(
                          'assets/images/app_icon.jpeg',
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stack) => const Icon(Icons.apartment, size: 40, color: Colors.teal),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('Log in', style: theme.textTheme.headlineSmall?.copyWith(color: Colors.white)),
                    const SizedBox(height: 16),
                    if (_error != null)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(_error!, style: const TextStyle(color: Colors.white)),
                      ),
                    _PillTextField(
                      controller: _email,
                      hint: 'Enter User Name',
                      icon: Icons.person_outline,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 12),
                    _PillTextField(
                      controller: _password,
                      hint: 'Enter Password',
                      icon: Icons.lock_outline,
                      obscure: _obscure,
                      onToggleObscure: () => setState(() => _obscure = !_obscure),
                    ),
                    const SizedBox(height: 20),
                    _GradientButton(
                      label: _loading ? 'SIGNING IN...' : 'SIGN IN',
                      onPressed: _loading ? null : _signIn,
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Branding
          Positioned(
            top: 28,
            left: 16,
            child: Text('EstateSuite', style: theme.textTheme.titleMedium?.copyWith(color: Colors.tealAccent)),
          ),
          Positioned(
            bottom: 16,
            right: 16,
            child: Text('© 2026. Developed by BLUE PIXELS SOLUTIONS FZE', style: theme.textTheme.labelSmall?.copyWith(color: Colors.white70)),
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
  const _PillTextField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.keyboardType,
    this.onToggleObscure,
  });
  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscure,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.9)),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.15),
        prefixIcon: Icon(icon, color: Colors.white),
        suffixIcon: onToggleObscure == null
            ? null
            : IconButton(
                onPressed: onToggleObscure,
                icon: Icon(obscure ? Icons.visibility_off : Icons.visibility, color: Colors.white),
              ),
        contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(40),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.6)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(40),
          borderSide: const BorderSide(color: Colors.tealAccent, width: 1.2),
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
        gradient: const LinearGradient(colors: [Color(0xFF1de9b6), Color(0xFF00bcd4)]),
        borderRadius: BorderRadius.circular(40),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 12, offset: const Offset(0, 6)),
        ],
      ),
      child: Center(
        child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
      ),
    );
    return GestureDetector(onTap: onPressed, child: AbsorbPointer(absorbing: onPressed == null, child: button));
  }
}
