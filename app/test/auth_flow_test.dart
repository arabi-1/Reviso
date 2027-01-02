import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reviso/features/auth/application/auth_repository.dart';

import 'support/fake_auth_repository.dart';
import 'support/test_app.dart';

Future<void> press(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'Welcome protects the shell and sign-in validates before dispatch',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final repo = FakeAuthRepository()..failure = AuthProblem.credentials;
      await pumpAuthApp(tester, repo);
      expect(find.text('Learn with clarity.'), findsOneWidget);
      expect(find.text('Daily study goal'), findsNothing);
      await press(tester, find.widgetWithText(OutlinedButton, 'Sign In'));
      await press(tester, find.widgetWithText(FilledButton, 'Sign In'));
      expect(find.text('Enter a valid email address.'), findsOneWidget);
      expect(repo.signInCalls, 0);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'student@example.test');
      await tester.enterText(fields.at(1), 'example-password');
      await press(tester, find.widgetWithText(FilledButton, 'Sign In'));
      expect(
        find.text('That email and password did not match.'),
        findsOneWidget,
      );
      expect(find.text('Daily study goal'), findsNothing);

      repo.failure = null;
      await press(tester, find.widgetWithText(FilledButton, 'Sign In'));
      expect(find.text('Daily study goal'), findsOneWidget);
      expect(find.text('Welcome back'), findsNothing);
    },
  );

  testWidgets(
    'Signup confirmation and password recovery follow the auth session',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(768, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final repo = FakeAuthRepository();
      await pumpAuthApp(tester, repo);
      await press(tester, find.text('Get Started'));
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Test Student');
      await tester.enterText(fields.at(1), 'student@example.test');
      await tester.enterText(fields.at(2), 'short');
      await press(tester, find.widgetWithText(FilledButton, 'Create Account'));
      expect(repo.signupCalls, 0);
      await tester.enterText(fields.at(2), 'example-password');
      await press(tester, find.widgetWithText(FilledButton, 'Create Account'));
      expect(find.textContaining('Check your email'), findsOneWidget);
      expect(find.text('Daily study goal'), findsNothing);
      await press(tester, find.widgetWithText(TextButton, 'Sign In'));
      await press(tester, find.text('Forgot Password'));
      await tester.enterText(
        find.byType(TextFormField),
        'student@example.test',
      );
      await press(tester, find.text('Send reset link'));
      expect(repo.recoveryCalls, 1);
      expect(find.textContaining('If an account matches'), findsOneWidget);

      repo.emit(
        const AuthSession(account: FakeAuthRepository.user, recovering: true),
      );
      await tester.pumpAndSettle();
      expect(find.text('Choose a new password'), findsOneWidget);
      expect(find.text('Daily study goal'), findsNothing);
      await tester.enterText(
        find.byType(TextFormField),
        'example-new-password',
      );
      await press(tester, find.text('Save new password'));
      expect(repo.updateCalls, 1);
      expect(find.text('Daily study goal'), findsOneWidget);
    },
  );

  testWidgets('Restores an authenticated profile and clears it on sign-out', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpSignedInApp(tester);
    expect(find.text('Daily study goal'), findsOneWidget);
    await press(tester, find.widgetWithText(ListTile, 'Profile and Settings'));
    expect(find.text('Test Student'), findsOneWidget);
    expect(find.text('student@example.test'), findsOneWidget);
    await press(tester, find.text('Sign Out'));
    expect(find.text('Learn with clarity.'), findsOneWidget);
    expect(find.text('student@example.test'), findsNothing);
    expect(find.byType(Navigator), findsOneWidget);
  });

  for (final width in [390.0, 768.0, 1440.0]) {
    for (final brightness in Brightness.values) {
      testWidgets('Welcome and sign-in fit at $width in ${brightness.name}', (
        tester,
      ) async {
        await tester.binding.setSurfaceSize(Size(width, 750));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final window = tester.binding.platformDispatcher;
        window.platformBrightnessTestValue = brightness;
        addTearDown(window.clearPlatformBrightnessTestValue);
        window.textScaleFactorTestValue = 1.3;
        addTearDown(window.clearTextScaleFactorTestValue);
        await pumpAuthApp(tester, FakeAuthRepository());
        final welcome = find.text('Learn with clarity.');
        expect(Theme.of(tester.element(welcome)).brightness, brightness);
        await press(tester, find.widgetWithText(OutlinedButton, 'Sign In'));
        expect(find.text('Welcome back'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
