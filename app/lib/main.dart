import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:reviso/app/app.dart';
import 'package:reviso/app/theme/app_theme.dart';
import 'package:reviso/core/config/supabase_config.dart';
import 'package:reviso/features/auth/application/auth_controller.dart';
import 'package:reviso/features/auth/application/auth_repository.dart';
import 'package:reviso/features/auth/data/auth_http_client.dart';
import 'package:reviso/features/auth/data/supabase_auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final initialization = _startAuth();
  runApp(
    FutureBuilder<AuthRepository?>(
      future: initialization,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            home: const Scaffold(
              body: Center(
                child: CircularProgressIndicator(
                  semanticsLabel: 'Starting Reviso',
                ),
              ),
            ),
          );
        }
        return ProviderScope(
          overrides: [authRepositoryProvider.overrideWithValue(snapshot.data)],
          child: const RevisoApp(),
        );
      },
    ),
  );
}

Future<AuthRepository?> _startAuth() async {
  if (SupabaseConfig.url.isNotEmpty &&
      SupabaseConfig.publishableKey.startsWith('sb_publishable_')) {
    try {
      await Supabase.initialize(
        url: SupabaseConfig.url,
        publishableKey: SupabaseConfig.publishableKey,
        httpClient: AuthHttpClient(http.Client()),
        debug: false,
      );
      return SupabaseAuthRepository(
        Supabase.instance.client,
        redirectTo: kIsWeb
            ? '${Uri.base.origin}/'
            : 'com.reviso.reviso://auth-callback/',
      );
    } catch (_) {
      // Keep configuration and SDK details out of runtime logs.
    }
  }
  return null;
}
