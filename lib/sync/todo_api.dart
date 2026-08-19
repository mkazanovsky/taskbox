/// What sync needs from the backend.
///
/// [MockApiClient] implements this today; the real HTTP client will
/// implement the same interface, so nothing above the transport changes.
abstract interface class TodoApi {
  /// GET /todos — the server's full todo list.
  Future<List<Map<String, dynamic>>> getTodos();

  /// PUT /todos — replaces the server's full todo list.
  Future<void> putTodos(List<Map<String, dynamic>> todos);
}
