import 'package:crafttech_admin/screen/admin_package_check_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'provider/admin_status_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AdminStatusProvider()),
      ],
      child: const CraftTechAdminApp(),
    ),
  );
}

class CraftTechAdminApp extends StatelessWidget {
  const CraftTechAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "CraftTech Admin",
      home: AdminScreen(),
    );
  }
}
