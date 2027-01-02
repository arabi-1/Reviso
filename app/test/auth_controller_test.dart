import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reviso/features/auth/application/auth_controller.dart';
import 'package:reviso/features/auth/application/auth_repository.dart';

import 'support/fake_auth_repository.dart';

void main() {
  late FakeAuthRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = FakeAuthRepository();
    container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
    );
  });

  tearDown(() async {
    container.dispose();
    await repository.dispose();
  });

  test(
    'Signup keeps the user signed out when confirmation is required',
    () async {
      final subscription = container.listen(authSessionProvider, (_, _) {});
      addTearDown(subscription.close);
      final initial = await container.read(authSessionProvider.future);
      expect(initial.account, isNull);
      final actions = container.read(authActionsProvider.notifier);
      await actions.signUp(
        'Test Student',
        'student@example.test',
        'example-password',
      );
      expect(
        container.read(authActionsProvider).notice,
        AuthNotice.confirmation,
      );
      expect(repository.currentSession.account, isNull);
    },
  );

  test(
    'Duplicate operations are ignored and errors use a safe category',
    () async {
      repository.failure = AuthProblem.credentials;
      final actions = container.read(authActionsProvider.notifier);
      await Future.wait([
        actions.signIn('student@example.test', 'example-password'),
        actions.signIn('student@example.test', 'example-password'),
      ]);
      expect(repository.signInCalls, 1);
      expect(
        container.read(authActionsProvider).problem,
        AuthProblem.credentials,
      );
      expect(container.read(authActionsProvider).busy, isFalse);
    },
  );

  test('Recovery request gives a neutral notice', () async {
    await container
        .read(authActionsProvider.notifier)
        .sendRecovery('student@example.test');
    expect(repository.recoveryCalls, 1);
    expect(container.read(authActionsProvider).notice, AuthNotice.recoverySent);
  });
}
