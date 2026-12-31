import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reviso/app/app_shell.dart';
import 'package:reviso/app/theme/app_theme.dart';
import 'package:reviso/app/theme/appearance.dart';

class RevisoApp extends ConsumerWidget {
  const RevisoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
    title: 'Reviso',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    themeMode: ref.watch(appearanceProvider),
    home: const AppShell(),
    routes: {AppearancePage.route: (_) => const AppearancePage()},
  );
}
