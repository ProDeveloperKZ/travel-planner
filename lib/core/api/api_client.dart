import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient(
    this._client, {
    required this.host,
    required this._store,
    this.timeout = const Duration(seconds: 10),
    this.allowHttpInDebug = false,
    this._hostResolver,
  });

  factory ApiClient.live({
    required String host,
    required SecureStore store,
    Duration timeout = const Duration(seconds: 10),
    bool allowHttpInDebug = false,
    String Function()? hostResolver,
  }) {
    return ApiClient(
      http.Client(),
      host: host,
      store: store,
      timeout: timeout,
      allowHttpInDebug: allowHttpInDebug,
      hostResolver: hostResolver,
    );
  }

  final http.Client _client;
  final SecureStore _store;
  final String host;
  final Duration timeout;
  final bool allowHttpInDebug;
  final String Function()? _hostResolver;

  String get activeHost => kDebugMode ? (_hostResolver?.call() ?? host) : host;

  static bool _isLocalHost(String rawHost) {
    final hostname = rawHost.split(':').first.toLowerCase();
    return hostname == '10.0.2.2' ||
        hostname == 'localhost' ||
        hostname == '127.0.0.1';
  }

  Uri buildUri(String path, [Map<String, String>? queryParameters]) {
    final targetHost = activeHost;
    final cleanQuery = (queryParameters == null || queryParameters.isEmpty)
        ? null
        : queryParameters;
    if (kDebugMode && allowHttpInDebug && _isLocalHost(targetHost)) {
      return Uri.http(targetHost, path, cleanQuery);
    }
    return Uri.https(targetHost, path, cleanQuery);
  }

  Future<Map<String, String>> _buildHeaders({bool jsonBody = false}) async {
    final token = await _store.readToken();
    return {
      'Accept': 'application/json',
      if (jsonBody) 'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<dynamic> get(
    String path, {
    Map<String, String>? queryParameters,
    Future<void>? cancelTrigger,
  }) async {
    final uri = buildUri(path, queryParameters);
    final headers = await _buildHeaders();
    final response = await _send(
      'GET',
      uri,
      headers: headers,
      cancelTrigger: cancelTrigger,
    );
    _check(response);
    return _decode(response);
  }

  Future<dynamic> post(
    String path, {
    required Object body,
    List<int> expectedStatuses = const [201],
    Future<void>? cancelTrigger,
  }) async {
    final uri = buildUri(path);
    final headers = await _buildHeaders(jsonBody: true);
    final response = await _send(
      'POST',
      uri,
      headers: headers,
      body: jsonEncode(body),
      cancelTrigger: cancelTrigger,
    );
    _check(response, expectedStatuses: expectedStatuses);
    return _decode(response);
  }

  Future<dynamic> put(
    String path, {
    required Object body,
    List<int> expectedStatuses = const [200],
    Future<void>? cancelTrigger,
  }) async {
    final uri = buildUri(path);
    final headers = await _buildHeaders(jsonBody: true);
    final response = await _send(
      'PUT',
      uri,
      headers: headers,
      body: jsonEncode(body),
      cancelTrigger: cancelTrigger,
    );
    _check(response, expectedStatuses: expectedStatuses);
    return _decode(response);
  }

  Future<void> delete(
    String path, {
    List<int> expectedStatuses = const [200, 204],
    Future<void>? cancelTrigger,
  }) async {
    final uri = buildUri(path);
    final headers = await _buildHeaders();
    final response = await _send(
      'DELETE',
      uri,
      headers: headers,
      cancelTrigger: cancelTrigger,
    );
    _check(response, expectedStatuses: expectedStatuses);
  }

  Future<http.Response> _send(
    String method,
    Uri uri, {
    required Map<String, String> headers,
    String? body,
    Future<void>? cancelTrigger,
  }) async {
    final abort = Completer<void>();
    var cancelledByCaller = false;
    if (cancelTrigger != null) {
      unawaited(
        cancelTrigger.then((_) {
          cancelledByCaller = true;
          if (!abort.isCompleted) {
            abort.complete();
          }
        }),
      );
    }

    final stopwatch = Stopwatch()..start();
    try {
      final request = http.AbortableRequest(
        method,
        uri,
        abortTrigger: abort.future,
      )..headers.addAll(headers);
      if (body != null) {
        request.body = body;
      }

      final response =
          await http.Response.fromStream(await _client.send(request)).timeout(
            timeout,
            onTimeout: () {
              if (!abort.isCompleted) {
                abort.complete();
              }
              throw TimeoutException('Request timed out', timeout);
            },
          );

      if (kDebugMode) {
        // Log only method, path, status, and duration; never headers or tokens.
        log(
          '$method ${uri.path} -> ${response.statusCode} '
          '(${stopwatch.elapsedMilliseconds}ms)',
          name: 'api',
        );
      }
      return response;
    } on SocketException {
      _debugLog('$method ${uri.path} -> SocketException', stopwatch);
      throw const NoConnectionException();
    } on TimeoutException {
      _debugLog('$method ${uri.path} -> TimeoutException', stopwatch);
      throw const NoConnectionException();
    } on http.RequestAbortedException {
      if (cancelledByCaller) {
        _debugLog('$method ${uri.path} -> Cancelled', stopwatch);
        throw const CancelledException();
      }
      _debugLog('$method ${uri.path} -> Aborted', stopwatch);
      throw const NoConnectionException();
    } on http.ClientException {
      if (cancelledByCaller) {
        _debugLog('$method ${uri.path} -> Cancelled', stopwatch);
        throw const CancelledException();
      }
      _debugLog('$method ${uri.path} -> ClientException', stopwatch);
      throw const NoConnectionException();
    }
  }

  void _debugLog(String message, Stopwatch stopwatch) {
    if (kDebugMode) {
      log('$message (${stopwatch.elapsedMilliseconds}ms)', name: 'api');
    }
  }

  void _check(http.Response response, {List<int>? expectedStatuses}) {
    final code = response.statusCode;
    if (code == 401) {
      throw const UnauthorizedException();
    }
    if (code == 404) {
      throw const NotFoundException();
    }
    if (code >= 500) {
      throw ServerException(code);
    }
    if (expectedStatuses != null && !expectedStatuses.contains(code)) {
      throw BadResponseException(
        'Expected HTTP ${expectedStatuses.join('/')}, got $code',
      );
    }
    if (code < 200 || code >= 300) {
      throw BadResponseException('Unexpected HTTP $code');
    }
  }

  dynamic _decode(http.Response response) {
    if (response.body.isEmpty) {
      return null;
    }
    try {
      return jsonDecode(response.body);
    } on FormatException catch (e) {
      throw BadResponseException('Invalid JSON: ${e.message}');
    }
  }

  void close() => _client.close();
}
