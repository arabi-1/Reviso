import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reviso/app/app.dart';
import 'package:reviso/features/auth/application/auth_controller.dart';
import 'package:reviso/features/auth/application/auth_repository.dart';

import 'fake_auth_repository.dart';

Future<void> pumpAuthApp(
  WidgetTester tester,
  FakeAuthRepository repository,
) async {
  addTearDown(repository.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
      child: const RevisoApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> pumpSignedInApp(WidgetTester tester) => pumpAuthApp(
  tester,
  FakeAuthRepository(
    initial: const AuthSession(account: FakeAuthRepository.user),
  ),
);
