import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reviso/app/app_shell.dart';
import 'package:reviso/app/theme/app_theme.dart';
import 'package:reviso/app/theme/appearance.dart';
import 'package:reviso/features/auth/application/auth_controller.dart';
import 'package:reviso/features/auth/presentation/auth_flow.dart';

class RevisoApp extends ConsumerWidget {
  const RevisoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authSessionProvider);
    final active = session.value;
    final account = active?.account;
    final protected = account != null && active?.recovering != true;
    final mode = switch (session) {
      AsyncLoading() => 'loading',
      _ when active?.recovering == true => 'recovery',
      _ when protected => 'account:${account.id}',
      _ => 'welcome',
    };
    return MaterialApp(
      key: ValueKey(mode),
      title: 'Reviso',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(appearanceProvider),
      initialRoute: '/',
      home: switch (mode) {
        'loading' => const Scaffold(
          body: Center(
            child: CircularProgressIndicator(
              semanticsLabel: 'Restoring session',
            ),
          ),
        ),
        'recovery' => const AuthForm(page: AuthPage.reset),
        _ when protected => AppShell(account: account),
        _ => WelcomeScreen(linkFailed: active?.linkFailed ?? false),
      },
      routes: {
        if (protected) AppearancePage.route: (_) => const AppearancePage(),
      },
    );
  }
}
