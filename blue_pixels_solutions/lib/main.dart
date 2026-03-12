import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'src/app.dart';
import 'src/core/config/app_config.dart';

// Entry point for the application.
// - Ensures Flutter bindings are initialized.
// - Initializes Firebase (if used by other features).
// - Boots the root App widget which hosts MaterialApp and navigation.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const App(tenantId: AppConfig.tenantId));
}
