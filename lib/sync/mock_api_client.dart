import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'todo_api.dart';

/// The backend, faked in memory.
///
/// Treat this as the real REST API. You own the backend contract too — add
/// or change endpoints as you wish (extend [TodoApi] accordingly).
///
/// [chaos] simulates real mobile network conditions; see [ChaosConfig].
class MockApiClient implements TodoApi {
  MockApiClient._();

  static final MockApiClient instance = MockApiClient._();

  final ChaosConfig chaos = ChaosConfig();

  final Random _random = Random();

  /// Server-side state. Lives as long as the app process.
  List<Map<String, dynamic>> _serverTodos = [];

  int _requestCount = 0;
  int get requestCount => _requestCount;

  @override
  Future<List<Map<String, dynamic>>> getTodos() async {
    await _latency();
    _requestCount++;
    _maybeReject();
    return _deepCopy(_serverTodos);
  }

  @override
  Future<void> putTodos(List<Map<String, dynamic>> todos) async {
    await _latency();
    _requestCount++;
    _maybeReject();
    _serverTodos = _deepCopy(todos);
    _maybeLoseResponse();
  }

  // --- test helpers ---

  List<Map<String, dynamic>> debugServerSnapshot() => _deepCopy(_serverTodos);

  void debugResetServer() {
    _serverTodos = [];
    _requestCount = 0;
  }

  // --- chaos internals ---

  Future<void> _latency() =>
      Future<void>.delayed(Duration(milliseconds: chaos.latencyMs));

  /// The request never reaches the server: nothing was applied.
  void _maybeReject() {
    if (_random.nextDouble() < chaos.errorRate) {
      throw ApiException('503 Service Unavailable (simulated)');
    }
  }

  /// The server applied the request, but the response never made it back:
  /// the caller sees an error for work that actually happened.
  void _maybeLoseResponse() {
    if (_random.nextDouble() < chaos.ambiguousRate) {
      throw ApiException(
          'Connection reset by peer (simulated; the request WAS applied)');
    }
  }

  List<Map<String, dynamic>> _deepCopy(List<Map<String, dynamic>> source) =>
      (jsonDecode(jsonEncode(source)) as List<dynamic>)
          .cast<Map<String, dynamic>>();
}

/// Network conditions for [MockApiClient]. All off by default.
class ChaosConfig {
  /// Every request takes this long.
  int latencyMs = 300;

  /// Probability [0..1] that a request is rejected. Nothing is applied.
  double errorRate = 0.0;

  /// Probability [0..1] that a mutating request is applied on the server
  /// but the caller still receives a network error. This is what flaky
  /// mobile networks really do.
  double ambiguousRate = 0.0;
}

class ApiException implements Exception {
  ApiException(this.message);

  final String message;

  @override
  String toString() => 'ApiException: $message';
}
