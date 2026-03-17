import 'package:flutter/material.dart';
import '../domain/login_models.dart';
import '../data/auth_api.dart';
import '../../../core/storage/app_storage.dart';
import '../../../ui/widgets/footer_brand.dart';
import 'branch_select_page.dart';

class CompanySelectPage extends StatefulWidget {
  final String tenantId;
  final LoginResponse login;
  const CompanySelectPage({super.key, required this.tenantId, required this.login});
  @override
  State<CompanySelectPage> createState() => _CompanySelectPageState();
}

class _CompanySelectPageState extends State<CompanySelectPage> {
  int? _selectedCompanyId;
  @override
  void initState() {
    super.initState();
    if (widget.login.userCompanies.isNotEmpty) {
      _selectedCompanyId = widget.login.userCompanies.first.companyId;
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
            errorBuilder: (context, error, stack) => Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF0f172a), Color(0xFF1f2937), Color(0xFF111827)],
                ),
              ),
            ),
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
                      radius: 44,
                      backgroundColor: Colors.white,
                      child: ClipOval(
                        child: Container(
                          color: Colors.white,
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
                                    const Icon(Icons.apartment, size: 40, color: Colors.teal),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('Select Company', style: theme.textTheme.headlineSmall?.copyWith(color: Colors.white)),
                    const SizedBox(height: 16),
                    // Dropdown populated from LoginResponse.userCompanies.
                    _CompanyDropdown(
                      companies: widget.login.userCompanies,
                      initialValue: _selectedCompanyId,
                      onChanged: (v) => setState(() => _selectedCompanyId = v),
                    ),
                    const SizedBox(height: 20),
                    _GradientLoginButton(
                      label: 'LOG IN',
                      onPressed: _selectedCompanyId == null
                          ? null
                          : () async {
                              try {
                                // Establish company context by calling selectCompany.
                                final api = AuthApi(tenantId: widget.tenantId);
                                final resp = await api.selectCompany(
                                  companyId: _selectedCompanyId!,
                                  userName: widget.login.userName,
                                  token: widget.login.token,
                                );
                                // Persist companyId + companyName for StartGate auto-login.
                                await AppStorage.saveCompanyId(resp.companyId);
                                final selectedCompany = widget.login.userCompanies.firstWhere(
                                  (c) => c.companyId == resp.companyId,
                                );
                                await AppStorage.saveCompanyName(selectedCompany.company);
                                if (!context.mounted) return;

                                // Navigate to branch selection. Branch page will handle
                                // saving the selected branch and routing to the dashboard.
                                if (!context.mounted) return;
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => BranchSelectPage(
                                      tenantId: widget.tenantId,
                                      token: widget.login.token,
                                      companyId: resp.companyId,
                                      companyName: selectedCompany.company,
                                    ),
                                  ),
                                );
                              } catch (e) {
                                // Present a short error message to the user on failures.
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(e.toString())),
                                );
                              }
                            },
                    ),
                    const SizedBox(height: 20),
                    const FooterBrand(),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 28,
            left: 16,
            child: SafeArea(child: Text('ESTATESUITE', style: theme.textTheme.titleMedium?.copyWith(color: Colors.tealAccent))),
          ),
        ],
      ),
    );
  }
}

class _CompanyDropdown extends StatelessWidget {
  final List<UserCompany> companies;
  final int? initialValue;
  final ValueChanged<int?> onChanged;
  const _CompanyDropdown({required this.companies, required this.initialValue, required this.onChanged});
  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int>(
      initialValue: initialValue,
      items: companies
          .map((c) => DropdownMenuItem<int>(
                value: c.companyId,
                child: Text(c.company),
              ))
          .toList(),
      onChanged: onChanged,
      style: const TextStyle(color: Colors.white),
      dropdownColor: Colors.black87,
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.15),
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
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

class _GradientLoginButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  const _GradientLoginButton({required this.label, this.onPressed});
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
