import 'package:flutter/material.dart';
import 'login_page.dart';
import '../../../core/storage/app_storage.dart';
import '../../dashboard/presentation/dashboard_page.dart';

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

    if (!mounted) return;

    // If we have an existing session with company + branch context,
    // restore directly to dashboard. Otherwise, show login.
    if (token != null && companyName != null && branchName != null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => DashboardPage(
            companyName: companyName,
            branchName: branchName,
          ),
        ),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => LoginPage(tenantId: widget.tenantId)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
