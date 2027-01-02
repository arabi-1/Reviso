import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reviso/app/app.dart';
import 'package:reviso/core/config/supabase_config.dart';
import 'package:reviso/features/auth/application/auth_controller.dart';
import 'package:reviso/features/auth/application/auth_repository.dart';
import 'package:reviso/features/auth/data/supabase_auth_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AuthRepository? repository;
  if (SupabaseConfig.url.isNotEmpty &&
      SupabaseConfig.publishableKey.startsWith('sb_publishable_')) {
    try {
      await Supabase.initialize(
        url: SupabaseConfig.url,
        publishableKey: SupabaseConfig.publishableKey,
        debug: false,
      );
      repository = SupabaseAuthRepository(
        Supabase.instance.client,
        redirectTo: kIsWeb
            ? '${Uri.base.origin}/'
            : 'com.reviso.reviso://auth-callback/',
      );
    } catch (_) {
      // Keep configuration and SDK details out of runtime logs.
    }
  }
  runApp(
    ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
      child: const RevisoApp(),
    ),
  );
}
