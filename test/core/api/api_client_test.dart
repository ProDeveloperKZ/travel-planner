import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:travel_planner/core/api/api_client.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/core/storage/secure_store.dart';

class _MemorySecureStore extends SecureStore {
  _MemorySecureStore([this.token]);

  String? token;

  @override
  Future<void> saveToken(String value) async => token = value;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> clear() async => token = null;
}

void main() {
  group('ApiClient', () {
    test('uses Uri.https and injects Bearer token when stored', () async {
      late http.Request captured;
      final client = MockClient((request) async {
        captured = request;
        return http.Response('{"ok": true}', 200);
      });
      final api = ApiClient(
        client,
        host: 'countries.dev',
        store: _MemorySecureStore('secret_tok'),
      );

      final result = await api.get('/name/japan');
      expect(result, {'ok': true});
      expect(captured.url.scheme, 'https');
      expect(captured.url.host, 'countries.dev');
      expect(captured.headers['Authorization'], 'Bearer secret_tok');
    });

    test('maps 401, 404, 503, SocketException, and invalid JSON', () async {
      Future<void> expectError(
        Future<http.Response> Function(http.Request) handler,
        Matcher matcher,
      ) async {
        final api = ApiClient(
          MockClient(handler),
          host: 'countries.dev',
          store: _MemorySecureStore(),
        );
        await expectLater(api.get('/x'), throwsA(matcher));
      }

      await expectError(
        (_) async => http.Response('', 401),
        isA<UnauthorizedException>(),
      );
      await expectError(
        (_) async => http.Response('', 404),
        isA<NotFoundException>(),
      );
      await expectError(
        (_) async => http.Response('', 503),
        isA<ServerException>(),
      );
      await expectError(
        (_) async => throw const SocketException('offline'),
        isA<NoConnectionException>(),
      );
      await expectError(
        (_) async => http.Response('not-json', 200),
        isA<BadResponseException>(),
      );
    });

    test('throws CancelledException when caller cancelTrigger fires', () async {
      final cancel = Completer<void>();
      final client = MockClient.streaming((request, bodyStream) async {
        if (request case final http.Abortable abortable) {
          await abortable.abortTrigger;
        }
        throw http.RequestAbortedException(request.url);
      });
      final api = ApiClient(
        client,
        host: 'countries.dev',
        store: _MemorySecureStore(),
      );

      final future = api.get('/alpha/JPN', cancelTrigger: cancel.future);
      cancel.complete();
      await expectLater(future, throwsA(isA<CancelledException>()));
    });
  });
}
