import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reviso/features/focus/application/focus_timer.dart';

void main() {
  testWidgets('Timer accounts for delayed ticks and excludes paused time', (
    tester,
  ) async {
    var elapsed = Duration.zero;
    final container = ProviderContainer(
      overrides: [focusClockProvider.overrideWithValue(() => elapsed)],
    );
    addTearDown(container.dispose);
    final timer = container.read(focusTimerProvider.notifier);
    FocusSession session() => container.read(focusTimerProvider);

    timer.adjust(-20);
    timer.start();
    elapsed += const Duration(seconds: 65);
    await tester.pump(const Duration(milliseconds: 200));
    expect(session().secondsLeft, 235);

    timer.pause();
    elapsed += const Duration(minutes: 10);
    timer.start();
    elapsed += const Duration(seconds: 235);
    await tester.pump(const Duration(milliseconds: 200));
    expect(session().status, SessionStatus.complete);
    expect(session().sessions, 1);
    expect(session().focusMinutes, 5);

    timer.reset();
    expect(session().secondsLeft, 300);
    expect(session().sessions, 1);
    timer.select(FocusMode.rest);
    expect(session().mode, FocusMode.rest);
    expect(session().status, SessionStatus.ready);
  });
}
