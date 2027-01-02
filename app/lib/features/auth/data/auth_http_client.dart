import 'dart:async';

import 'package:http/http.dart' as http;

/// Bounds Auth requests through receipt of the complete response.
class AuthHttpClient extends http.BaseClient {
  AuthHttpClient(this._client, {this.deadline = const Duration(seconds: 12)});

  final http.Client _client;
  final Duration deadline;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (request is! http.Request || !request.url.path.startsWith('/auth/v1/')) {
      return _client.send(request);
    }

    final abort = Completer<void>();
    final outgoing =
        http.AbortableRequest(
            request.method,
            request.url,
            abortTrigger: abort.future,
          )
          ..headers.addAll(request.headers)
          ..bodyBytes = request.bodyBytes
          ..followRedirects = request.followRedirects
          ..maxRedirects = request.maxRedirects
          ..persistentConnection = request.persistentConnection;

    final response = await _receive(outgoing).timeout(
      deadline,
      onTimeout: () {
        abort.complete();
        throw http.ClientException('Authentication request timed out.');
      },
    );
    return http.StreamedResponse(
      Stream.value(response.bodyBytes),
      response.statusCode,
      contentLength: response.contentLength,
      request: request,
      headers: response.headers,
      isRedirect: response.isRedirect,
      persistentConnection: response.persistentConnection,
      reasonPhrase: response.reasonPhrase,
    );
  }

  Future<http.Response> _receive(http.BaseRequest request) async =>
      http.Response.fromStream(await _client.send(request));

  @override
  void close() {
    _client.close();
    super.close();
  }
}
