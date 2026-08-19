import 'package:flutter_test/flutter_test.dart';
import 'package:taskbox/models/todo.dart';

void main() {
  test('Todo survives a JSON round trip', () {
    final todo = Todo(title: 'Buy milk', done: true);
    final restored = Todo.fromJson(todo.toJson());

    expect(restored.title, 'Buy milk');
    expect(restored.done, true);
    expect(restored.updatedAt, todo.updatedAt);
  });
}
