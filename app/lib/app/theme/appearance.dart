import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final appearanceProvider = NotifierProvider<AppearanceController, ThemeMode>(
  AppearanceController.new,
);

class AppearanceController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  void select(ThemeMode mode) => state = mode;
}

class AppearancePage extends ConsumerWidget {
  const AppearancePage({super.key});

  static const route = '/settings/appearance';

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Appearance')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: RadioGroup<ThemeMode>(
            groupValue: ref.watch(appearanceProvider),
            onChanged: (mode) {
              if (mode != null) {
                ref.read(appearanceProvider.notifier).select(mode);
              }
            },
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                for (final (mode, label) in const [
                  (ThemeMode.system, 'System'),
                  (ThemeMode.light, 'Light'),
                  (ThemeMode.dark, 'Dark'),
                ])
                  RadioListTile(value: mode, title: Text(label)),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
