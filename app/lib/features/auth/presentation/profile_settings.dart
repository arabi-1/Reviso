import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reviso/app/theme/appearance.dart';
import 'package:reviso/features/auth/application/auth_controller.dart';
import 'package:reviso/features/auth/application/auth_repository.dart';
import 'package:reviso/features/auth/presentation/auth_flow.dart';
import 'package:reviso/shared/editorial.dart';

class ProfileSettings extends ConsumerWidget {
  const ProfileSettings({super.key, required this.account});

  final Account account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final action = ref.watch(authActionsProvider);
    final name = account.name ?? 'Reviso account';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeading('Profile & settings'),
        const SizedBox(height: 24),
        EditorialPanel(
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: colors.primaryContainer,
                foregroundColor: colors.onPrimaryContainer,
                child: const Icon(Icons.person_outline),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: Theme.of(context).textTheme.titleLarge),
                    if (account.email.isNotEmpty) Text(account.email),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const SectionTitle('Preferences'),
        EditorialPanel(
          padding: EdgeInsets.zero,
          child: ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: const Text('Appearance'),
            subtitle: Text(switch (ref.watch(appearanceProvider)) {
              ThemeMode.system => 'System',
              ThemeMode.light => 'Light',
              ThemeMode.dark => 'Dark',
            }),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.pushNamed(context, AppearancePage.route),
          ),
        ),
        const SizedBox(height: 24),
        const SectionTitle('Privacy & account'),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: action.busy
                ? null
                : () {
                    ref.read(authActionsProvider.notifier).signOut();
                  },
            icon: const Icon(Icons.logout),
            label: const Text('Sign Out'),
          ),
        ),
        if (action.problem case final problem?)
          Semantics(liveRegion: true, child: Text(authProblemMessage(problem))),
      ],
    );
  }
}
