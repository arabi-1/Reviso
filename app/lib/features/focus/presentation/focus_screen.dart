import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reviso/features/focus/application/focus_timer.dart';
import 'package:reviso/shared/editorial.dart';

class FocusScreen extends ConsumerWidget {
  const FocusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(focusTimerProvider);
    final timer = ref.read(focusTimerProvider.notifier);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final running = session.status == SessionStatus.running;
    final time =
        '${(session.secondsLeft ~/ 60).toString().padLeft(2, '0')}:'
        '${(session.secondsLeft % 60).toString().padLeft(2, '0')}';
    final illustration = Image.asset(
      isDark ? 'assets/focus-dark.jpg' : 'assets/focus-light.jpg',
      height: 220,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
    );
    final controls = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SegmentedButton<FocusMode>(
          segments: const [
            ButtonSegment(value: FocusMode.focus, label: Text('Focus')),
            ButtonSegment(value: FocusMode.rest, label: Text('Break')),
          ],
          showSelectedIcon: false,
          selected: {session.mode},
          onSelectionChanged: (selected) => timer.select(selected.single),
        ),
        const SizedBox(height: 24),
        Semantics(
          label:
              '${session.secondsLeft ~/ 60} minutes ${session.secondsLeft % 60} seconds remaining',
          excludeSemantics: true,
          child: Text(
            time,
            style: theme.textTheme.displaySmall?.copyWith(
              fontFamily: 'Spline Sans Mono',
              fontSize: 56,
              height: 1.1,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(switch (session.status) {
          SessionStatus.ready =>
            session.mode == FocusMode.focus
                ? 'Ready for quiet focus'
                : 'Ready for a short break',
          SessionStatus.running =>
            session.mode == FocusMode.focus
                ? 'Focus in progress'
                : 'Break in progress',
          SessionStatus.paused => 'Paused',
          SessionStatus.complete => 'Session complete',
        }),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton(
              onPressed:
                  session.status == SessionStatus.ready &&
                      session.length.inMinutes > 5
                  ? () => timer.adjust(-5)
                  : null,
              child: const Text('−5 min'),
            ),
            OutlinedButton(
              onPressed:
                  session.status == SessionStatus.ready &&
                      session.length.inMinutes < 90
                  ? () => timer.adjust(5)
                  : null,
              child: const Text('+5 min'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              onPressed: running ? timer.pause : timer.start,
              icon: Icon(running ? Icons.pause : Icons.play_arrow),
              label: Text(switch (session.status) {
                SessionStatus.running => 'Pause',
                SessionStatus.paused => 'Resume',
                _ =>
                  session.mode == FocusMode.focus
                      ? 'Start Focus'
                      : 'Start Break',
              }),
            ),
            TextButton(onPressed: timer.reset, child: const Text('Reset')),
          ],
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeading('Focus mode'),
        const SizedBox(height: 8),
        const Text('Set aside time for one study task.'),
        const SizedBox(height: 24),
        EditorialPanel(
          radius: 28,
          child: LayoutBuilder(
            builder: (context, constraints) => constraints.maxWidth >= 630
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Row(
                      children: [
                        Expanded(child: illustration),
                        Expanded(child: controls),
                      ],
                    ),
                  )
                : Column(
                    children: [
                      illustration,
                      const SizedBox(height: 12),
                      controls,
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 24),
        const SectionTitle('Focus summary'),
        const Text('Completed in this app session'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 24,
          runSpacing: 12,
          children: [
            _Metric(value: '${session.focusMinutes} min', label: 'Focus time'),
            _Metric(value: '${session.sessions}', label: 'Focus sessions'),
          ],
        ),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(value, style: Theme.of(context).textTheme.titleLarge),
      Text(label),
    ],
  );
}
