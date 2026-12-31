import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reviso/app/app.dart';

void main() {
  testWidgets('Review reveals, hides, navigates, rates and restarts', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const ProviderScope(child: RevisoApp()));
    await tester.tap(find.widgetWithText(TextButton, 'Review'));
    await tester.pumpAndSettle();

    Future<void> tap(String label) async {
      final target = find.text(label);
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    expect(find.text('Question 1 of 3'), findsOneWidget);
    await tap('Next card');
    expect(find.text('Question 2 of 3'), findsOneWidget);
    await tap('Previous');
    await tap('Reveal answer');
    expect(find.textContaining('penalty proportional'), findsOneWidget);
    await tap('Hide answer');
    expect(find.textContaining('penalty proportional'), findsNothing);

    for (final rating in ['Again', 'Good', 'Easy']) {
      await tap('Reveal answer');
      await tap(rating);
    }
    expect(find.text('Session complete'), findsOneWidget);
    await tap('Review again');
    expect(find.text('0 of 3 cards rated'), findsOneWidget);
  });

  for (final width in [390.0, 768.0, 1280.0, 1440.0]) {
    for (final brightness in Brightness.values) {
      testWidgets('Core layouts fit at $width in ${brightness.name}', (
        tester,
      ) async {
        await tester.binding.setSurfaceSize(Size(width, 900));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        tester.binding.platformDispatcher.platformBrightnessTestValue =
            brightness;
        addTearDown(
          tester.binding.platformDispatcher.clearPlatformBrightnessTestValue,
        );
        tester.binding.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(
          tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
        );

        await tester.pumpWidget(const ProviderScope(child: RevisoApp()));
        expect(find.textContaining('Daily study goal'), findsOneWidget);
        final navigationType = width >= 1000 ? ListTile : TextButton;
        for (final (name, heading) in [
          ('Focus', 'Focus mode'),
          ('Review', 'Flashcard review'),
        ]) {
          await tester.tap(find.widgetWithText(navigationType, name));
          await tester.pumpAndSettle();
          expect(find.text(heading), findsOneWidget);
          expect(
            Theme.of(tester.element(find.text(heading))).brightness,
            brightness,
          );
          expect(tester.takeException(), isNull);
        }
      });
    }
  }
}
