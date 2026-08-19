/// A single todo item.
class Todo {
  String title;
  bool done;
  DateTime updatedAt;

  Todo({
    required this.title,
    this.done = false,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'title': title,
    'done': done,
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory Todo.fromJson(Map<String, dynamic> json) => Todo(
    title: json['title'] as String,
    done: json['done'] as bool? ?? false,
    updatedAt: DateTime.parse(json['updatedAt'] as String),
  );
}
