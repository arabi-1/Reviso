class Account {
  const Account({required this.id, required this.email, this.name});

  final String id;
  final String email;
  final String? name;
}

class AuthSession {
  const AuthSession({
    this.account,
    this.recovering = false,
    this.linkFailed = false,
  });

  final Account? account;
  final bool recovering;
  final bool linkFailed;
}

enum AuthProblem {
  credentials,
  unconfirmed,
  password,
  network,
  mailDelivery,
  rateLimit,
  registrationDisabled,
  unavailable,
}

class AuthFailure implements Exception {
  const AuthFailure(this.problem);

  final AuthProblem problem;
}

abstract interface class AuthRepository {
  AuthSession get currentSession;
  Stream<AuthSession> get sessions;

  Future<void> signIn(String email, String password);
  Future<bool> signUp(String name, String email, String password);
  Future<void> sendRecovery(String email);
  Future<void> updatePassword(String password);
  Future<void> signInWithGoogle();
  Future<void> signOut();
}
