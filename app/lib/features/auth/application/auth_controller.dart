import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reviso/features/auth/application/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository?>((ref) => null);

final authSessionProvider = StreamProvider<AuthSession>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return repository?.sessions ?? Stream.value(const AuthSession());
});

enum AuthNotice { confirmation, recoverySent, passwordChanged }

typedef AuthActionState = ({
  bool busy,
  AuthProblem? problem,
  AuthNotice? notice,
});

final authActionsProvider = NotifierProvider<AuthActions, AuthActionState>(
  AuthActions.new,
);

class AuthActions extends Notifier<AuthActionState> {
  @override
  AuthActionState build() => (busy: false, problem: null, notice: null);

  void clear() {
    if (!state.busy) state = build();
  }

  Future<void> signIn(String email, String password) =>
      _run((repository) async {
        await repository.signIn(email.trim(), password);
        return null;
      });

  Future<void> signUp(String name, String email, String password) =>
      _run((repository) async {
        final signedIn = await repository.signUp(
          name.trim(),
          email.trim(),
          password,
        );
        return signedIn ? null : AuthNotice.confirmation;
      });

  Future<void> sendRecovery(String email) => _run((repository) async {
    await repository.sendRecovery(email.trim());
    return AuthNotice.recoverySent;
  });

  Future<void> updatePassword(String password) => _run((repository) async {
    await repository.updatePassword(password);
    return AuthNotice.passwordChanged;
  });

  Future<void> google() => _run((repository) async {
    await repository.signInWithGoogle();
    return null;
  });

  Future<void> signOut() => _run((repository) async {
    await repository.signOut();
    return null;
  });

  Future<void> _run(
    Future<AuthNotice?> Function(AuthRepository) operation,
  ) async {
    if (state.busy) return;
    final repository = ref.read(authRepositoryProvider);
    state = (busy: true, problem: null, notice: null);
    try {
      if (repository == null) throw const AuthFailure(AuthProblem.unavailable);
      final notice = await operation(
        repository,
      ).timeout(const Duration(seconds: 20));
      if (ref.mounted) state = (busy: false, problem: null, notice: notice);
    } on TimeoutException {
      if (ref.mounted) {
        state = (busy: false, problem: AuthProblem.network, notice: null);
      }
    } on AuthFailure catch (error) {
      if (ref.mounted) {
        state = (busy: false, problem: error.problem, notice: null);
      }
    } catch (_) {
      if (ref.mounted) {
        state = (busy: false, problem: AuthProblem.unavailable, notice: null);
      }
    }
  }
}
