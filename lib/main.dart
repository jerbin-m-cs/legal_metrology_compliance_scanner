import 'package:flutter/material.dart';

import 'config/app_config.dart';
import 'screens/role_selection_screen.dart';
import 'utils/app_colors.dart';


void main() {
  runApp(const LmcsApp());
}

class LmcsApp extends StatelessWidget {
  const LmcsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        scaffoldBackgroundColor: AppColors.background,
      ),
      home: const RoleSelectionScreen(),
    );
  }
}