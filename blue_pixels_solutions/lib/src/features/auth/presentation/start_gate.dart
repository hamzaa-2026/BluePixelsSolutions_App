import 'package:flutter/material.dart';
import '../data/auth_api.dart';
import '../../dashboard/presentation/dashboard_page.dart';
import 'login_page.dart';
import '../../../core/storage/app_storage.dart';
import '../domain/login_models.dart';

class StartGate extends StatefulWidget {
  final String tenantId;
  const StartGate({super.key, required this.tenantId});
  @override
  State<StartGate> createState() => _StartGateState();
}

class _StartGateState extends State<StartGate> {
  @override
  void initState() {
    super.initState();
    _route();
  }

  Future<void> _route() async {
    // Auto-login logic:
    // 1) Read persisted session artifacts (token, username, companyId).
    // 2) If all exist, validate session via selectCompany.
    // 3) Navigate safely (mounted checks) to Dashboard on success,
    //    otherwise clear session and present LoginPage.
    final token = await AppStorage.getToken();
    final userName = await AppStorage.getUserName();
    final companyId = await AppStorage.getCompanyId();
    if (!mounted) return;
    if (token == null || token.isEmpty || userName == null || companyId == null) {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => LoginPage(tenantId: widget.tenantId)));
      return;
    }
    try {
      final api = AuthApi(tenantId: widget.tenantId);
      final SelectCompanyResponse resp = await api.selectCompany(companyId: companyId, userName: userName, token: token);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (_) => DashboardPage(
          tenantId: widget.tenantId,
          userName: userName,
          companyId: resp.companyId,
          menus: resp.groupedMenusList,
          token: token,
          subscription: resp.subscription,
        ),
      ));
    } catch (_) {
      // Network errors or invalid session:
      // Clear persisted artifacts and route back to LoginPage.
      await AppStorage.clearToken();
      await AppStorage.clearUserName();
      await AppStorage.clearCompanyId();
      await AppStorage.clearBranch();
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => LoginPage(tenantId: widget.tenantId)));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Lightweight loading UI while session validation runs.
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
