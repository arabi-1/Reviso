import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

enum FocusMode { focus, rest }

enum SessionStatus { ready, running, paused, complete }

class FocusSession {
  const FocusSession({
    this.mode = FocusMode.focus,
    this.length = const Duration(minutes: 25),
    this.remaining = const Duration(minutes: 25),
    this.status = SessionStatus.ready,
    this.sessions = 0,
    this.focusMinutes = 0,
  });

  final FocusMode mode;
  final Duration length;
  final Duration remaining;
  final SessionStatus status;
  final int sessions;
  final int focusMinutes;

  int get secondsLeft =>
      (remaining.inMicroseconds + Duration.microsecondsPerSecond - 1) ~/
      Duration.microsecondsPerSecond;

  FocusSession copyWith({
    FocusMode? mode,
    Duration? length,
    Duration? remaining,
    SessionStatus? status,
    int? sessions,
    int? focusMinutes,
  }) => FocusSession(
    mode: mode ?? this.mode,
    length: length ?? this.length,
    remaining: remaining ?? this.remaining,
    status: status ?? this.status,
    sessions: sessions ?? this.sessions,
    focusMinutes: focusMinutes ?? this.focusMinutes,
  );
}

final focusClockProvider = Provider<Duration Function()>((ref) {
  final stopwatch = Stopwatch()..start();
  return () => stopwatch.elapsed;
});

final focusTimerProvider = NotifierProvider<FocusTimer, FocusSession>(
  FocusTimer.new,
);

class FocusTimer extends Notifier<FocusSession> {
  Timer? _ticker;
  Duration _deadline = Duration.zero;
  late Duration Function() _clock;

  @override
  FocusSession build() {
    _clock = ref.watch(focusClockProvider);
    ref.onDispose(() => _ticker?.cancel());
    return const FocusSession();
  }

  void select(FocusMode mode) {
    if (mode == state.mode) return;
    _ticker?.cancel();
    final length = Duration(minutes: mode == FocusMode.focus ? 25 : 5);
    state = state.copyWith(
      mode: mode,
      length: length,
      remaining: length,
      status: SessionStatus.ready,
    );
  }

  void adjust(int minutes) {
    if (state.status != SessionStatus.ready) return;
    final length = Duration(
      minutes: (state.length.inMinutes + minutes).clamp(5, 90),
    );
    state = state.copyWith(length: length, remaining: length);
  }

  void start() {
    if (state.status == SessionStatus.running) return;
    final remaining = state.status == SessionStatus.complete
        ? state.length
        : state.remaining;
    _deadline = _clock() + remaining;
    state = state.copyWith(status: SessionStatus.running, remaining: remaining);
    _ticker = Timer.periodic(
      const Duration(milliseconds: 200),
      (_) => _update(),
    );
  }

  void pause() {
    if (state.status != SessionStatus.running) return;
    _update();
    _ticker?.cancel();
    if (state.status == SessionStatus.running) {
      state = state.copyWith(status: SessionStatus.paused);
    }
  }

  void reset() {
    _ticker?.cancel();
    state = state.copyWith(
      remaining: state.length,
      status: SessionStatus.ready,
    );
  }

  void _update() {
    // A delayed callback only delays repainting. The deadline is monotonic.
    final remaining = _deadline - _clock();
    if (remaining > Duration.zero) {
      state = state.copyWith(remaining: remaining);
      return;
    }
    _ticker?.cancel();
    final completedFocus = state.mode == FocusMode.focus;
    state = state.copyWith(
      remaining: Duration.zero,
      status: SessionStatus.complete,
      sessions: state.sessions + (completedFocus ? 1 : 0),
      focusMinutes:
          state.focusMinutes + (completedFocus ? state.length.inMinutes : 0),
    );
  }
}
