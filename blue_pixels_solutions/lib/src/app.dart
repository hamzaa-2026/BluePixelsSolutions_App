 import 'package:flutter/material.dart';
 import 'package:flutter_riverpod/flutter_riverpod.dart';
 import 'features/auth/presentation/start_gate.dart';
import 'core/theme/app_theme.dart';
 // Root widget of the application.
 // - Wraps MaterialApp in ProviderScope (ready for Riverpod usage).
 // - Configures locale and supported locales.
 // - Sets StartGate as the initial route.
 class App extends StatelessWidget {
   final String tenantId;
   const App({super.key, required this.tenantId});
   @override
   Widget build(BuildContext context) {
     return ProviderScope(
       child: MaterialApp(
         debugShowCheckedModeBanner: false,
         locale: const Locale('en'),
         supportedLocales: const [Locale('en'), Locale('ar')],
         theme: AppTheme.light(),
        // Initial navigation entry point.
        home: StartGate(tenantId: tenantId),
       ),
     );
   }
 }
