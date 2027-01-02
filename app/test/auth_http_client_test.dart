import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:reviso/features/auth/application/auth_repository.dart';
import 'package:reviso/features/auth/data/auth_http_client.dart';
import 'package:reviso/features/auth/data/supabase_auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  testWidgets('An Auth HTTP deadline aborts a stalled request', (tester) async {
    final transport = _StalledClient();
    final client = AuthHttpClient(
      transport,
      deadline: const Duration(seconds: 2),
    );
    addTearDown(client.close);
    final result = expectLater(
      client.post(Uri.parse('https://project.example.test/auth/v1/recover')),
      throwsA(isA<http.ClientException>()),
    );
    await tester.pump(const Duration(seconds: 2));
    await result;
    expect(transport.aborted, isTrue);
  });

  for (final (code, status, message, expected) in [
    (
      'over_email_send_rate_limit',
      429,
      'Too many requests',
      AuthProblem.rateLimit,
    ),
    (
      'email_address_not_authorized',
      400,
      'Email rejected',
      AuthProblem.mailDelivery,
    ),
    (
      'unexpected_failure',
      500,
      'Error sending confirmation email',
      AuthProblem.mailDelivery,
    ),
    (
      'signup_disabled',
      422,
      'Signup disabled',
      AuthProblem.registrationDisabled,
    ),
  ]) {
    test('Classifies $code without exposing the upstream message', () async {
      final client = SupabaseClient(
        'https://project.example.test',
        'test-publishable-key',
        authOptions: AuthClientOptions(pkceAsyncStorage: _TestStorage()),
        httpClient: MockClient(
          (_) async => http.Response(
            jsonEncode({'error_code': code, 'msg': message}),
            status,
            headers: {'content-type': 'application/json'},
          ),
        ),
      );
      final repository = SupabaseAuthRepository(
        client,
        redirectTo: 'http://localhost:8080/',
      );
      addTearDown(() async {
        await repository.dispose();
        await client.dispose();
      });
      await expectLater(
        repository.signUp(
          'Test Student',
          'student@example.test',
          'example-password',
        ),
        throwsA(
          isA<AuthFailure>().having(
            (error) => error.problem,
            'problem',
            expected,
          ),
        ),
      );
    });
  }
}

class _StalledClient extends http.BaseClient {
  bool aborted = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final cancel = (request as http.AbortableRequest).abortTrigger!;
    await cancel;
    aborted = true;
    throw http.RequestAbortedException();
  }
}

class _TestStorage extends GotrueAsyncStorage {
  final _items = <String, String>{};

  @override
  Future<String?> getItem({required String key}) async => _items[key];

  @override
  Future<void> setItem({required String key, required String value}) async {
    _items[key] = value;
  }

  @override
  Future<void> removeItem({required String key}) async {
    _items.remove(key);
  }
}
