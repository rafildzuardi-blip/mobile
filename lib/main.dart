import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app_info.dart';
import 'auth_gate.dart';
import 'firebase_options.dart'; // dibuat otomatis oleh "flutterfire configure"

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const BengkelKuApp());
}

class BengkelKuApp extends StatelessWidget {
  const BengkelKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppInfo.nama,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.oranye,
          primary: AppColors.oranye,
        ),
        scaffoldBackgroundColor: AppColors.latar,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.gelap,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      home: const AuthGate(),
    );
  }
}
