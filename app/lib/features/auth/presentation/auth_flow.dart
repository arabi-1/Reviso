import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reviso/core/config/supabase_config.dart';
import 'package:reviso/features/auth/application/auth_controller.dart';
import 'package:reviso/features/auth/application/auth_repository.dart';
import 'package:reviso/shared/editorial.dart';

enum AuthPage { signIn, signUp, recovery, reset }

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, this.linkFailed = false});

  final bool linkFailed;

  void _open(BuildContext context, AuthPage page) {
    Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: (_) => AuthForm(page: page)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final illustration = Image.asset(
      'assets/auth/welcome.png',
      width: 310,
      height: 310,
      color: theme.colorScheme.onSurface,
      colorBlendMode: BlendMode.srcIn,
      excludeFromSemantics: true,
    );
    final intro = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeading('Learn with clarity.'),
        const SizedBox(height: 12),
        const Text(
          'A study companion for notes, flashcards, concept maps, and deep focus.',
        ),
        if (linkFailed) ...[
          const SizedBox(height: 12),
          Semantics(
            liveRegion: true,
            child: const Text(
              'This sign-in link could not be used. Request a new link and open it in the same browser or device.',
            ),
          ),
        ],
        const SizedBox(height: 28),
        FilledButton(
          onPressed: () => _open(context, AuthPage.signUp),
          child: const Text('Get Started'),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => _open(context, AuthPage.signIn),
          child: const Text('Sign In'),
        ),
      ],
    );
    return Scaffold(
      appBar: AppBar(title: const _Wordmark()),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 760;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: wide ? 840 : 440,
                    minHeight: (constraints.maxHeight - 48).clamp(
                      0,
                      double.infinity,
                    ),
                  ),
                  child: wide
                      ? Row(
                          children: [
                            Expanded(child: illustration),
                            const SizedBox(width: 48),
                            Expanded(child: intro),
                          ],
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            illustration,
                            const SizedBox(height: 12),
                            intro,
                          ],
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class AuthForm extends ConsumerStatefulWidget {
  const AuthForm({super.key, required this.page});

  final AuthPage page;

  @override
  ConsumerState<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends ConsumerState<AuthForm> {
  final _key = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  AuthPage get _page => widget.page;
  bool get _signIn => _page == AuthPage.signIn;
  bool get _signUp => _page == AuthPage.signUp;
  bool get _recovery => _page == AuthPage.recovery;
  bool get _reset => _page == AuthPage.reset;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _open(AuthPage page, {bool replace = false}) {
    ref.read(authActionsProvider.notifier).clear();
    final route = MaterialPageRoute<void>(builder: (_) => AuthForm(page: page));
    if (replace) {
      Navigator.of(context).pushReplacement(route);
    } else {
      Navigator.of(context).push(route);
    }
  }

  Future<void> _submit() async {
    if (ref.read(authActionsProvider).busy || !_key.currentState!.validate()) {
      return;
    }
    FocusScope.of(context).unfocus();
    final actions = ref.read(authActionsProvider.notifier);
    switch (_page) {
      case AuthPage.signIn:
        await actions.signIn(_email.text, _password.text);
      case AuthPage.signUp:
        await actions.signUp(_name.text, _email.text, _password.text);
      case AuthPage.recovery:
        await actions.sendRecovery(_email.text);
      case AuthPage.reset:
        await actions.updatePassword(_password.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final action = ref.watch(authActionsProvider);
    final ready = ref.watch(authRepositoryProvider) != null;
    final busy = action.busy;
    final title = switch (_page) {
      AuthPage.signIn => 'Welcome back',
      AuthPage.signUp => 'Create account',
      AuthPage.recovery => 'Reset your password',
      AuthPage.reset => 'Choose a new password',
    };
    final description = switch (_page) {
      AuthPage.signIn =>
        'Sign in to pick up your notes, flashcards, and focus sessions.',
      AuthPage.signUp =>
        'Set up your personal space for notes, flashcards, and quiet study.',
      AuthPage.recovery =>
        'Enter the email address for your account to request a reset link.',
      AuthPage.reset => 'Use a new password with at least 8 characters.',
    };
    final button = switch (_page) {
      AuthPage.signIn => 'Sign In',
      AuthPage.signUp => 'Create Account',
      AuthPage.recovery => 'Send reset link',
      AuthPage.reset => 'Save new password',
    };
    final notice = switch (action.notice) {
      AuthNotice.confirmation when _signUp =>
        'Check your email for a confirmation link, then sign in.',
      AuthNotice.recoverySent when _recovery =>
        'If an account matches that address, you will receive a reset link.',
      _ => null,
    };
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(title: const _Wordmark()),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 36),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: AutofillGroup(
                  child: Form(
                    key: _key,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        PageHeading(title),
                        const SizedBox(height: 8),
                        Text(description),
                        const SizedBox(height: 24),
                        if (_signUp) ...[
                          TextFormField(
                            controller: _name,
                            enabled: !busy,
                            decoration: _field('Full name'),
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.name],
                            validator: (input) {
                              final name = input?.trim() ?? '';
                              return name.isEmpty || name.length > 100
                                  ? 'Enter a name of 1 to 100 characters.'
                                  : null;
                            },
                          ),
                          const SizedBox(height: 16),
                        ],
                        if (!_reset)
                          TextFormField(
                            controller: _email,
                            enabled: !busy,
                            decoration: _field('Email'),
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: _recovery
                                ? TextInputAction.done
                                : TextInputAction.next,
                            autofillHints: const [AutofillHints.email],
                            onFieldSubmitted: _recovery && ready
                                ? (_) => _submit()
                                : null,
                            validator: (input) {
                              final email = input?.trim() ?? '';
                              return RegExp(
                                        r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                                      ).hasMatch(email) &&
                                      email.length <= 254
                                  ? null
                                  : 'Enter a valid email address.';
                            },
                          ),
                        if (!_recovery) ...[
                          if (!_reset) const SizedBox(height: 16),
                          TextFormField(
                            controller: _password,
                            enabled: !busy,
                            obscureText: _obscure,
                            autocorrect: false,
                            enableSuggestions: false,
                            textInputAction: TextInputAction.done,
                            autofillHints: [
                              _signIn
                                  ? AutofillHints.password
                                  : AutofillHints.newPassword,
                            ],
                            decoration:
                                _field(
                                  _reset ? 'New password' : 'Password',
                                ).copyWith(
                                  suffixIcon: IconButton(
                                    tooltip: _obscure
                                        ? 'Show password'
                                        : 'Hide password',
                                    onPressed: () =>
                                        setState(() => _obscure = !_obscure),
                                    icon: Icon(
                                      _obscure
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                    ),
                                  ),
                                ),
                            onFieldSubmitted: ready ? (_) => _submit() : null,
                            validator: (input) {
                              final password = input ?? '';
                              if (password.isEmpty) {
                                return 'Enter your password.';
                              }
                              if (!_signIn &&
                                  (password.runes.length < 8 ||
                                      utf8.encode(password).length > 72)) {
                                return 'Use at least 8 characters and at most 72 bytes.';
                              }
                              return null;
                            },
                          ),
                        ],
                        if (_signIn)
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: busy
                                  ? null
                                  : () => _open(AuthPage.recovery),
                              child: const Text('Forgot Password'),
                            ),
                          ),
                        if (!ready ||
                            action.problem != null ||
                            notice != null) ...[
                          const SizedBox(height: 16),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              !ready
                                  ? 'Supabase is not configured for this build.'
                                  : notice ??
                                        authProblemMessage(action.problem!),
                              style: TextStyle(
                                color: notice == null
                                    ? Theme.of(context).colorScheme.error
                                    : null,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                        if (busy)
                          const LinearProgressIndicator(
                            semanticsLabel: 'Please wait',
                          ),
                        FilledButton(
                          onPressed: ready && !busy ? _submit : null,
                          child: Text(button),
                        ),
                        if (_signIn) ...[
                          const SizedBox(height: 16),
                          OutlinedButton(
                            onPressed:
                                ready && !busy && SupabaseConfig.googleEnabled
                                ? ref.read(authActionsProvider.notifier).google
                                : null,
                            child: const Text('Continue with Google'),
                          ),
                          if (!SupabaseConfig.googleEnabled)
                            const Padding(
                              padding: EdgeInsets.only(top: 8),
                              child: Text(
                                'Google sign-in is pending provider setup.',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          TextButton(
                            onPressed: busy
                                ? null
                                : () => _open(AuthPage.signUp, replace: true),
                            child: const Text('Create Account'),
                          ),
                        ],
                        if (_signUp)
                          TextButton(
                            onPressed: busy
                                ? null
                                : () => _open(AuthPage.signIn, replace: true),
                            child: const Text('Sign In'),
                          ),
                        if (_reset)
                          TextButton(
                            onPressed: busy
                                ? null
                                : ref
                                      .read(authActionsProvider.notifier)
                                      .signOut,
                            child: const Text('Cancel and sign out'),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _field(String label) => InputDecoration(
    labelText: label,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
  );
}

String authProblemMessage(AuthProblem problem) => switch (problem) {
  AuthProblem.credentials => 'That email and password did not match.',
  AuthProblem.unconfirmed =>
    'Confirm your email using the link we sent before signing in.',
  AuthProblem.password =>
    'Choose a stronger password you have not used before.',
  AuthProblem.network =>
    'The request did not finish. Check your connection and try again.',
  AuthProblem.mailDelivery =>
    'We could not send the email. If this persists, contact the app owner.',
  AuthProblem.rateLimit =>
    'Too many requests. Wait before trying again and check your inbox first.',
  AuthProblem.registrationDisabled =>
    'Account registration is currently closed.',
  AuthProblem.unavailable =>
    'Unable to complete the request. Please try again.',
};

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) =>
      Text('Reviso', style: Theme.of(context).textTheme.headlineSmall);
}
