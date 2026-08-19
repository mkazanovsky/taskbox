import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/todo.dart';

/// The single source of truth for todos.
///
/// The whole list lives in memory and is written back to local storage as
/// one JSON document after every change. Widgets listen to this directly.
class TodoRepository extends ChangeNotifier {
  TodoRepository._();

  static final TodoRepository instance = TodoRepository._();

  static const _storageKey = 'taskbox.todos';

  final List<Todo> todos = [];

  bool _loaded = false;
  bool get loaded => _loaded;

  /// Reads the saved list from disk. Called once at startup.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw) as List<dynamic>;
      todos
        ..clear()
        ..addAll(decoded.map((e) => Todo.fromJson(e as Map<String, dynamic>)));
    }
    _loaded = true;
    notifyListeners();
  }

  void add(String title) {
    todos.add(Todo(title: title));
    _save();
    notifyListeners();
  }

  void toggleAt(int index) {
    final todo = todos[index];
    todo.done = !todo.done;
    todo.updatedAt = DateTime.now();
    _save();
    notifyListeners();
  }

  void updateTitleAt(int index, String title) {
    final todo = todos[index];
    todo.title = title;
    todo.updatedAt = DateTime.now();
    _save();
    notifyListeners();
  }

  void removeAt(int index) {
    todos.removeAt(index);
    _save();
    notifyListeners();
  }

  /// Replaces the local list wholesale.
  void replaceAll(List<Todo> fresh) {
    todos
      ..clear()
      ..addAll(fresh);
    _save();
    notifyListeners();
  }

  void _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(todos.map((t) => t.toJson()).toList()),
    );
  }
}
