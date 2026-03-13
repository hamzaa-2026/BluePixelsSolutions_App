import 'package:flutter/material.dart';
import 'login_page.dart';
import '../../../core/storage/app_storage.dart';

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
    // For now, always route to LoginPage as other screens were removed.
    // We also clear session artifacts to ensure a fresh start.
    await AppStorage.clearToken();
    await AppStorage.clearUserName();
    await AppStorage.clearCompanyId();
    await AppStorage.clearBranch();
    
    if (!mounted) return;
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
