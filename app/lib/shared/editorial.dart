import 'package:flutter/material.dart';
import 'package:reviso/app/theme/app_theme.dart';

class EditorialPanel extends StatelessWidget {
  const EditorialPanel({
    super.key,
    required this.child,
    this.highlight = false,
    this.muted = false,
    this.padding = const EdgeInsets.all(20),
    this.radius = Layout.radius,
  });

  final Widget child;
  final bool highlight;
  final bool muted;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: highlight
            ? colors.primaryContainer
            : muted
            ? colors.surfaceContainerLow
            : colors.surfaceContainerLowest,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: child,
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Semantics(
      header: true,
      child: Text(title, style: Theme.of(context).textTheme.headlineSmall),
    ),
  );
}

class PageHeading extends StatelessWidget {
  const PageHeading(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(title, style: Theme.of(context).textTheme.headlineLarge),
  );
}
