import 'package:flutter/material.dart';
import 'login_page.dart';
import '../../../core/storage/app_storage.dart';
import '../../dashboard/presentation/main_menu_page.dart';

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
    final token = await AppStorage.getToken();
    final companyName = await AppStorage.getCompanyName();
    final branchName = await AppStorage.getBranchName();
    final userType = await AppStorage.getUserType();
    final groupedMenusJson = await AppStorage.getGroupedMenusJson();

    if (!mounted) return;

    final hasToken = token != null && token.trim().isNotEmpty;
    final hasCompanyBranch =
        (companyName != null && companyName.trim().isNotEmpty) &&
            (branchName != null && branchName.trim().isNotEmpty);
    final hasAdminContext =
        (userType != null && userType.trim().isNotEmpty) ||
            (groupedMenusJson != null && groupedMenusJson.trim().isNotEmpty);

    final branchEmpty = branchName == null || branchName.trim().isEmpty;
    final hasGroupedMenus =
        groupedMenusJson != null && groupedMenusJson.trim().isNotEmpty;

    // Prefer admin home when server menus exist but branch is not selected.
    // Avoids treating an admin session as customer when groupedMenusJson is present.
    if (hasToken && hasGroupedMenus && branchEmpty) {
      await AppStorage.saveCustomerPortalSession(false);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => MainMenuPage(
            companyName:
                (userType != null && userType.trim().isNotEmpty)
                    ? userType.trim()
                    : 'Admin Portal',
            branchName: '',
          ),
        ),
      );
      return;
    }

    // Customer: token + company + branch names (full portal context).
    if (hasToken && hasCompanyBranch) {
      await AppStorage.saveCustomerPortalSession(true);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => MainMenuPage(
            companyName: companyName.trim(),
            branchName: branchName.trim(),
          ),
        ),
      );
      return;
    }

    // Admin-style: token + menus or userType, without requiring company/branch.
    if (hasToken && hasAdminContext) {
      await AppStorage.saveCustomerPortalSession(false);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => MainMenuPage(
            companyName:
                (userType != null && userType.trim().isNotEmpty)
                    ? userType.trim()
                    : 'Admin Portal',
            branchName: '',
          ),
        ),
      );
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => LoginPage(tenantId: widget.tenantId)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
