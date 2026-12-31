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
    ('Summarize the OSI transport layer', 'Computer Networks · 20 min'),
    ('Complete 15 active recall cards', 'Machine Learning · 15 min'),
    ('Map subnetting and CIDR routing', 'Computer Networks · 25 min'),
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
      radius: 20,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Machine Learning · Lecture 6',
            style: theme.textTheme.labelMedium,
          ),
          const SizedBox(height: 4),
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
                subtitle: const Text('Machine Learning · 14 due'),
                trailing: const Icon(Icons.chevron_right),
                onTap: onReview,
              ),
              const Divider(),
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.style_outlined),
                title: Text('TCP Congestion Control'),
                subtitle: Text('Computer Networks · 9 due · preview'),
              ),
            ],
          ),
        ),
      ],
    );
    final tools = LayoutBuilder(
      builder: (context, constraints) {
        final toolWidth = constraints.maxWidth < 300
            ? constraints.maxWidth
            : (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final (name, icon, action) in [
              ('Ask Reviso', Icons.auto_awesome_outlined, onAssistant),
              ('Concept Map', Icons.account_tree_outlined, onConceptMap),
            ])
              SizedBox(
                width: toolWidth,
                child: EditorialPanel(
                  radius: 20,
                  padding: EdgeInsets.zero,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: action,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor:
                                  theme.colorScheme.primaryContainer,
                              foregroundColor:
                                  theme.colorScheme.onPrimaryContainer,
                              child: Icon(icon, size: 18),
                            ),
                            const SizedBox(height: 8),
                            Text(name, style: theme.textTheme.titleSmall),
                            const Text('In development'),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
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
            const EditorialPanel(
              muted: true,
              radius: 20,
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 12,
                    children: [
                      Text('Daily study goal'),
                      Text('45 / 60 min · Sample data'),
                    ],
                  ),
                  SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: 0.75,
                    minHeight: 8,
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                    semanticsLabel: 'Daily study goal progress',
                  ),
                ],
              ),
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
