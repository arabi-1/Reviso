/// Public build-time settings supplied with --dart-define-from-file.
abstract final class SupabaseConfig {
  static const url = String.fromEnvironment('SUPABASE_URL');
  static const publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );
  static const googleEnabled = bool.fromEnvironment('SUPABASE_GOOGLE_ENABLED');
}
