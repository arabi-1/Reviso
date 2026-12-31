import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reviso/app/theme/app_theme.dart';
import 'package:reviso/shared/editorial.dart';

final _tasks = NotifierProvider<_TaskChecks, Set<int>>(_TaskChecks.new);

class _TaskChecks extends Notifier<Set<int>> {
  @override
  Set<int> build() => {};

  void toggle(int index) {
    final updated = {...state};
    if (!updated.remove(index)) updated.add(index);
    state = updated;
  }
}

class TodayScreen extends ConsumerWidget {
  const TodayScreen({
    super.key,
    required this.onReview,
    required this.onAssistant,
    required this.onConceptMap,
  });

  final VoidCallback onReview;
  final VoidCallback onAssistant;
  final VoidCallback onConceptMap;

  static const _plan = [
    ('Summarize the OSI transport layer', 'Computer Networks Â· 20 min'),
    ('Complete 15 active recall cards', 'Machine Learning Â· 15 min'),
    ('Map subnetting and CIDR routing', 'Computer Networks Â· 25 min'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final date = MaterialLocalizations.of(context).formatFullDate(now);
    final greeting = switch (now.hour) {
      < 12 => 'Good morning',
      < 18 => 'Good afternoon',
      _ => 'Good evening',
    };
    final checks = ref.watch(_tasks);
    final study = EditorialPanel(
      highlight: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('CONTINUE STUDYING', style: theme.textTheme.labelMedium),
          const SizedBox(height: 12),
          const SectionTitle('Gradient Descent & Backprop'),
          const Text('Pick up with optimization notes and active recall.'),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onReview,
            icon: const Icon(Icons.arrow_forward, size: 18),
            label: const Text('Continue review'),
          ),
        ],
      ),
    );
    final plan = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle("Today's plan"),
        EditorialPanel(
          child: Column(
            children: [
              for (final (index, task) in _plan.indexed) ...[
                if (index > 0) const Divider(),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(task.$1),
                  subtitle: Text(task.$2),
                  value: checks.contains(index),
                  onChanged: (_) => ref.read(_tasks.notifier).toggle(index),
                ),
              ],
            ],
          ),
        ),
      ],
    );
    final reviews = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('Due for review'),
        EditorialPanel(
          child: Column(
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.style_outlined),
                title: const Text('Gradient Descent & Backprop'),
                subtitle: const Text('Machine Learning Â· 14 due'),
                trailing: const Icon(Icons.chevron_right),
                onTap: onReview,
              ),
              const Divider(),
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.style_outlined),
                title: Text('TCP Congestion Control'),
                subtitle: Text('Computer Networks Â· 9 due Â· preview'),
              ),
            ],
          ),
        ),
      ],
    );
    final tools = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('Study tools'),
        EditorialPanel(
          child: Column(
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.auto_awesome_outlined),
                title: const Text('Ask Reviso'),
                subtitle: const Text('In development'),
                onTap: onAssistant,
              ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.account_tree_outlined),
                title: const Text('Concept Map'),
                subtitle: const Text('In development'),
                onTap: onConceptMap,
              ),
            ],
          ),
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 850;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(date, style: theme.textTheme.labelMedium),
            const SizedBox(height: 8),
            Semantics(
              header: true,
              child: Text(
                greeting,
                style: wide
                    ? theme.textTheme.headlineLarge
                    : theme.textTheme.headlineMedium,
              ),
            ),
            const SizedBox(height: 20),
            const Text('Daily study goal Â· 45 / 60 min Â· Sample data'),
            const SizedBox(height: 8),
            const LinearProgressIndicator(
              value: 0.75,
              minHeight: 8,
              borderRadius: BorderRadius.all(Radius.circular(8)),
              semanticsLabel: 'Daily study goal progress',
            ),
            const SizedBox(height: Layout.sectionGap),
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 7, child: _sections([study, plan])),
                  const SizedBox(width: 24),
                  Expanded(flex: 5, child: _sections([reviews, tools])),
                ],
              )
            else
              _sections([study, tools, reviews, plan]),
          ],
        );
      },
    );
  }

  Widget _sections(List<Widget> sections) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (index, section) in sections.indexed) ...[
        if (index > 0) const SizedBox(height: Layout.sectionGap),
        section,
      ],
    ],
  );
}
