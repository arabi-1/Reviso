import 'dart:async';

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
    if (_account(_auth.currentSession) == null) _emit(const AuthSession());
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
  Future<void> sendRecovery(String email) => _mapErrors(
    () => _auth.resetPasswordForEmail(email, redirectTo: redirectTo),
  );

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
    } on AuthRetryableFetchException {
      throw const AuthFailure(AuthProblem.network);
    } on AuthException catch (error) {
      throw AuthFailure(switch (error.code) {
        'invalid_credentials' => AuthProblem.credentials,
        'email_not_confirmed' => AuthProblem.unconfirmed,
        'weak_password' || 'same_password' => AuthProblem.password,
        _ => AuthProblem.unavailable,
      });
    }
  }
}
