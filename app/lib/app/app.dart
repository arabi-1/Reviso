import 'package:flutter/material.dart';
import 'package:reviso/app/theme/app_theme.dart';
import 'package:reviso/core/constants/app_constants.dart';
import 'package:reviso/features/home/presentation/home_screen.dart';

/// Root widget for the Reviso application.
class RevisoApp extends StatelessWidget {
  const RevisoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const HomeScreen(),
    );
  }
}
