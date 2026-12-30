import 'package:flutter/material.dart';
import 'package:reviso/core/constants/app_constants.dart';

/// Minimal placeholder screen verifying that Reviso launches cleanly.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppConstants.appName,
                style: textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(AppConstants.appTagline, style: textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}
