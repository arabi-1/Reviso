import 'dart:async';
import 'dart:convert';

import 'package:reviso/features/auth/application/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(SupabaseClient client, {required this.redirectTo})
    : _auth = client.auth {
    _session = AuthSession(account: _account(_auth.currentSession));
    _subscription = _auth.onAuthStateChange.listen(
      _authChanged,
      onError: _authError,
    );
  }

  final GoTrueClient _auth;
  final String redirectTo;
  late final StreamSubscription<AuthState> _subscription;
  final _changes = StreamController<AuthSession>.broadcast(sync: true);
  late AuthSession _session;

  @override
  AuthSession get currentSession => _session;

  @override
  Stream<AuthSession> get sessions => Stream.multi((controller) {
    final sub = _changes.stream.listen(
      controller.add,
      onDone: controller.close,
    );
    controller.onCancel = sub.cancel;
    controller.add(_session);
  });

  static Account? _account(Session? session) {
    if (session == null || session.isExpired) return null;
    final user = session.user;
    final name = user.userMetadata?['full_name'];
    return Account(
      id: user.id,
      email: user.email ?? '',
      name: name is String && name.trim().isNotEmpty ? name.trim() : null,
    );
  }

  void _authChanged(AuthState state) {
    final account = _account(state.session);
    _emit(
      AuthSession(
        account: account,
        recovering:
            account != null &&
            (state.event == AuthChangeEvent.passwordRecovery ||
                _session.recovering),
      ),
    );
  }

  void _authError(Object error) {
    if (_account(_auth.currentSession) != null) return;
    const linkErrors = {
      'otp_expired',
      'bad_code_verifier',
      'flow_state_expired',
      'flow_state_not_found',
      'access_denied',
    };
    _emit(
      AuthSession(
        linkFailed:
            error is AuthPKCEGrantCodeExchangeError ||
            (error is AuthException &&
                (linkErrors.contains(error.code) ||
                    linkErrors.contains(error.statusCode) ||
                    error.message ==
                        'Code verifier could not be found in local storage.')),
      ),
    );
  }

  void _emit(AuthSession session) {
    _session = session;
    _changes.add(session);
  }

  Future<void> dispose() async {
    await _subscription.cancel();
    await _changes.close();
  }

  @override
  Future<void> signIn(String email, String password) => _mapErrors(() async {
    await _auth.signInWithPassword(email: email, password: password);
  });

  @override
  Future<bool> signUp(String name, String email, String password) =>
      _mapErrors(() async {
        final response = await _auth.signUp(
          email: email,
          password: password,
          data: {'full_name': name},
          emailRedirectTo: redirectTo,
        );
        return response.session != null;
      });

  @override
  Future<void> sendRecovery(String email) => _mapErrors(() async {
    try {
      await _auth.resetPasswordForEmail(email, redirectTo: redirectTo);
    } on AuthException catch (error) {
      if (error.code != 'user_not_found') rethrow;
    }
  });

  @override
  Future<void> updatePassword(String password) => _mapErrors(() async {
    await _auth.updateUser(UserAttributes(password: password));
    _emit(AuthSession(account: _account(_auth.currentSession)));
  });

  @override
  Future<void> signInWithGoogle() => _mapErrors(() async {
    final launched = await _auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: redirectTo,
    );
    if (!launched) throw const AuthFailure(AuthProblem.unavailable);
  });

  @override
  Future<void> signOut() =>
      _mapErrors(() => _auth.signOut(scope: SignOutScope.local));

  Future<T> _mapErrors<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on AuthRetryableFetchException catch (error) {
      throw AuthFailure(
        _isDeliveryError(error)
            ? AuthProblem.mailDelivery
            : AuthProblem.network,
      );
    } on AuthException catch (error) {
      throw AuthFailure(switch ((error.code, error.statusCode)) {
        ('invalid_credentials', _) => AuthProblem.credentials,
        ('email_not_confirmed', _) => AuthProblem.unconfirmed,
        ('weak_password' || 'same_password', _) => AuthProblem.password,
        ('over_email_send_rate_limit' || 'over_request_rate_limit', _) ||
        (_, '429') => AuthProblem.rateLimit,
        ('email_address_not_authorized' || 'email_provider_disabled', _) =>
          AuthProblem.mailDelivery,
        ('signup_disabled', _) => AuthProblem.registrationDisabled,
        (
          'request_timeout' || 'hook_timeout' || 'hook_timeout_after_retry',
          _,
        ) =>
          AuthProblem.network,
        _ when _isDeliveryError(error) => AuthProblem.mailDelivery,
        _ => AuthProblem.unavailable,
      });
    }
  }

  bool _isDeliveryError(AuthException error) {
    var message = error.message;
    // GoTrue wraps 5xx responses in a retryable error with the original body.
    if (error is AuthRetryableFetchException && message.startsWith('{')) {
      try {
        final payload = jsonDecode(message);
        if (payload is Map) {
          final description = payload['msg'] ?? payload['message'];
          if (description is String) message = description;
        }
      } on FormatException {
        return false;
      }
    }
    final lower = message.toLowerCase();
    return lower.startsWith('error sending confirmation email') ||
        lower.startsWith('error sending recovery email');
  }
}
