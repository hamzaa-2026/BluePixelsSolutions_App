 import 'package:flutter/material.dart';
 import 'package:flutter_riverpod/flutter_riverpod.dart';
 import 'features/properties/presentation/property_list_page.dart';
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
         home: PropertyListPage(tenantId: tenantId),
       ),
     );
   }
 }
