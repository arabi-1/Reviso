import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reviso/app/app.dart';

void main() {
  testWidgets('Switches from compact navigation to desktop sidebar', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const ProviderScope(child: RevisoApp()));

    expect(find.text('Reviso'), findsOneWidget);
    expect(find.byTooltip('More destinations'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Focus'));
    await tester.pumpAndSettle();
    expect(find.text('Focus'), findsWidgets);

    await tester.binding.setSurfaceSize(const Size(1440, 1024));
    await tester.pumpAndSettle();
    expect(find.byTooltip('More destinations'), findsNothing);
    expect(
      tester.widget<ListTile>(find.widgetWithText(ListTile, 'Focus')).selected,
      isTrue,
    );
    expect(find.widgetWithText(ListTile, 'Planner'), findsOneWidget);
  });

  testWidgets('Appearance exposes dark, light and system modes', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1440, 1024));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const ProviderScope(child: RevisoApp()));
    await tester.tap(find.text('Profile and Settings').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Appearance'));
    await tester.pumpAndSettle();

    for (final (label, mode) in [
      ('Dark', ThemeMode.dark),
      ('Light', ThemeMode.light),
      ('System', ThemeMode.system),
    ]) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        mode,
      );
    }
  });
}
