import '../models/todo.dart';

/// Reusable sync building blocks, left by the previous developer.
///
/// Everything here is implemented and works in isolation — except
/// [sameTodos], which never got finished.
class SyncHelpers {
  const SyncHelpers._();

  /// Decodes a server response into models.
  static List<Todo> todosFromJson(List<Map<String, dynamic>> json) =>
      json.map(Todo.fromJson).toList();

  /// Encodes models for a request body.
  static List<Map<String, dynamic>> todosToJson(List<Todo> todos) =>
      todos.map((todo) => todo.toJson()).toList();

  /// When was this list last edited? Epoch for an empty list.
  static DateTime lastEditTime(List<Todo> todos) {
    var newest = DateTime.fromMillisecondsSinceEpoch(0);
    for (final todo in todos) {
      if (todo.updatedAt.isAfter(newest)) newest = todo.updatedAt;
    }
    return newest;
  }

  /// Merges the local and the server lists into a single up-to-date state.
  /// The side that was edited more recently is the fresher one.
  static List<Todo> merge(List<Todo> local, List<Todo> remote) {
    if (lastEditTime(local).isAfter(lastEditTime(remote))) {
      return local;
    }
    return remote;
  }

  /// True when both sides already hold the same todos, so the round trip
  /// can be skipped.
  ///
  /// The server does not guarantee any ordering, so [a] and [b] must be
  /// compared ignoring order.
  ///
  /// TODO(rk): implement. Never settled on what makes two todos "the same
  /// one" — decide that first. Returning false is always safe: it just
  /// means a redundant round trip when nothing changed.
  static bool sameTodos(List<Todo> a, List<Todo> b) {
    return false;
  }
}
