import 'package:flutter/material.dart';
import 'package:reviso/app/theme/app_theme.dart';
import 'package:reviso/app/theme/appearance.dart';
import 'package:reviso/features/focus/presentation/focus_screen.dart';
import 'package:reviso/features/review/presentation/review_screen.dart';
import 'package:reviso/features/today/presentation/today_screen.dart';
import 'package:reviso/shared/editorial.dart';

enum Destination {
  today('Today', Icons.today_outlined),
  study('Study', Icons.menu_book_outlined),
  review('Review', Icons.style_outlined),
  focus('Focus', Icons.timer_outlined),
  planner('Planner', Icons.event_note_outlined),
  analytics('Analytics', Icons.bar_chart_outlined),
  settings('Profile and Settings', Icons.person_outline),
  assistant('Ask Reviso', Icons.auto_awesome_outlined),
  conceptMap('Concept Map', Icons.account_tree_outlined);

  const Destination(this.label, this.icon);

  final String label;
  final IconData icon;

  static const primary = [today, study, review, focus];
  static const desktop = [...primary, planner, analytics, settings];
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final _history = <Destination>[];
  Destination _selected = Destination.today;

  void _select(Destination destination) {
    if (_selected == destination) return;
    setState(() {
      _history.add(_selected);
      _selected = destination;
    });
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final desktop = constraints.maxWidth >= Layout.desktop;
      final colors = Theme.of(context).colorScheme;
      return PopScope(
        canPop: _history.isEmpty,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && _history.isNotEmpty) {
            setState(() => _selected = _history.removeLast());
          }
        },
        child: Scaffold(
          appBar: desktop
              ? null
              : AppBar(
                  title: const _Wordmark(),
                  actions: [
                    PopupMenuButton<Destination>(
                      tooltip: 'More destinations',
                      onSelected: _select,
                      icon: const Icon(Icons.person_outline),
                      itemBuilder: (_) => [
                        for (final item in Destination.desktop.skip(4))
                          PopupMenuItem(value: item, child: Text(item.label)),
                      ],
                    ),
                  ],
                ),
          bottomNavigationBar: desktop ? null : _bottomBar(context),
          body: SafeArea(
            child: Row(
              children: [
                if (desktop) ...[
                  _sidebar(context),
                  VerticalDivider(width: 1, color: colors.outlineVariant),
                ],
                Expanded(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1280),
                      child: SingleChildScrollView(
                        key: PageStorageKey(_selected),
                        padding: EdgeInsets.all(
                          desktop ? Layout.wideMargin : Layout.compactMargin,
                        ),
                        child: _destinationPage(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  Widget _destinationPage() => switch (_selected) {
    Destination.focus => const FocusScreen(),
    Destination.review => const ReviewScreen(),
    Destination.today => TodayScreen(
      onReview: () => _select(Destination.review),
      onAssistant: () => _select(Destination.assistant),
      onConceptMap: () => _select(Destination.conceptMap),
    ),
    _ => _developmentPage(),
  };

  Widget _developmentPage() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      PageHeading(_selected.label),
      const SizedBox(height: Layout.gap),
      if (_selected == Destination.settings) ...[
        const Text('Profile will be available after account integration.'),
        ListTile(
          leading: const Icon(Icons.palette_outlined),
          title: const Text('Appearance'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.pushNamed(context, AppearancePage.route),
        ),
      ] else
        const Text('This workspace is in development.'),
    ],
  );

  Widget _sidebar(BuildContext context) => Container(
    width: 256,
    color: Theme.of(context).colorScheme.surfaceContainerLow,
    child: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(12, 8, 12, 24),
          child: _Wordmark(),
        ),
        for (final item in Destination.desktop)
          ListTile(
            selected: item == _selected,
            selectedTileColor: Theme.of(context).colorScheme.primaryContainer,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            leading: Icon(item.icon),
            title: Text(item.label),
            onTap: () => _select(item),
          ),
      ],
    ),
  );

  Widget _bottomBar(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Divider(),
            Row(
              children: [
                for (final item in Destination.primary)
                  Expanded(
                    child: Semantics(
                      selected: item == _selected,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: item == _selected
                              ? colors.primary
                              : colors.onSurfaceVariant,
                          backgroundColor: item == _selected
                              ? colors.primaryContainer
                              : null,
                          shape: const RoundedRectangleBorder(),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                        ),
                        onPressed: () => _select(item),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [Icon(item.icon), Text(item.label)],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) =>
      Text('Reviso', style: Theme.of(context).textTheme.headlineSmall);
}
