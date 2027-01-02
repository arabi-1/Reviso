import 'dart:async';

import 'package:reviso/features/auth/application/auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AuthSession initial = const AuthSession()})
    : _session = initial;

  static const user = Account(
    id: 'test-account',
    email: 'student@example.test',
    name: 'Test Student',
  );
  AuthSession _session;
  final _events = StreamController<AuthSession>.broadcast(sync: true);

  AuthProblem? failure;
  bool confirmationRequired = true;
  int signInCalls = 0;
  int signupCalls = 0;
  int recoveryCalls = 0;
  int updateCalls = 0;

  @override
  AuthSession get currentSession => _session;

  @override
  Stream<AuthSession> get sessions => Stream.multi((controller) {
    final sub = _events.stream.listen(controller.add, onDone: controller.close);
    controller.onCancel = sub.cancel;
    controller.add(_session);
  });

  void emit(AuthSession session) {
    _session = session;
    _events.add(session);
  }

  Future<void> dispose() => _events.close();

  void _check() {
    final problem = failure;
    if (problem != null) throw AuthFailure(problem);
  }

  @override
  Future<void> signIn(String email, String password) async {
    signInCalls++;
    _check();
    emit(const AuthSession(account: user));
  }

  @override
  Future<bool> signUp(String name, String email, String password) async {
    signupCalls++;
    _check();
    if (!confirmationRequired) emit(const AuthSession(account: user));
    return !confirmationRequired;
  }

  @override
  Future<void> sendRecovery(String email) async {
    recoveryCalls++;
    _check();
  }

  @override
  Future<void> updatePassword(String password) async {
    updateCalls++;
    _check();
    emit(const AuthSession(account: user));
  }

  @override
  Future<void> signInWithGoogle() async => _check();

  @override
  Future<void> signOut() async {
    _check();
    emit(const AuthSession());
  }
}
