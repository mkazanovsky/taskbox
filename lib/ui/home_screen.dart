import 'package:flutter/material.dart';

import '../data/todo_repository.dart';
import '../sync/sync_engine.dart';
import '../sync/todo_sync_engine.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _repository = TodoRepository.instance;

  @override
  void initState() {
    super.initState();
    _repository.load();
  }

  Future<void> _addTodo() async {
    final title = await _promptForTitle(
      dialogTitle: 'New todo',
      confirmLabel: 'Add',
    );
    if (title != null) {
      _repository.add(title);
    }
  }

  Future<void> _editTodo(int index) async {
    final title = await _promptForTitle(
      dialogTitle: 'Edit todo',
      confirmLabel: 'Save',
      initialText: _repository.todos[index].title,
    );
    if (title != null) {
      _repository.updateTitleAt(index, title);
    }
  }

  /// Shows a one-field dialog and returns the trimmed title,
  /// or null when cancelled or left empty.
  Future<String?> _promptForTitle({
    required String dialogTitle,
    required String confirmLabel,
    String initialText = '',
  }) async {
    final title = await showDialog<String>(
      context: context,
      builder: (context) => _TitlePromptDialog(
        title: dialogTitle,
        confirmLabel: confirmLabel,
        initialText: initialText,
      ),
    );
    final trimmed = title?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    return trimmed;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Taskbox'),
      ),
      body: ListenableBuilder(
        listenable: _repository,
        builder: (context, _) {
          if (!_repository.loaded) {
            return const Center(child: CircularProgressIndicator());
          }
          final todos = _repository.todos;
          if (todos.isEmpty) {
            return const Center(child: Text('Nothing to do. Enjoy it.'));
          }
          return ListView.builder(
            itemCount: todos.length,
            itemBuilder: (context, index) {
              final todo = todos[index];
              return ListTile(
                leading: Checkbox(
                  value: todo.done,
                  onChanged: (_) => _repository.toggleAt(index),
                ),
                title: Text(
                  todo.title,
                  style: todo.done
                      ? const TextStyle(
                          decoration: TextDecoration.lineThrough,
                          color: Colors.grey,
                        )
                      : null,
                ),
                onTap: () => _editTodo(index),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _repository.removeAt(index),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addTodo,
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: const _SyncStatusBar(),
    );
  }
}

/// A one-field dialog. Owns its [TextEditingController] so the controller
/// lives exactly as long as the dialog does.
class _TitlePromptDialog extends StatefulWidget {
  const _TitlePromptDialog({
    required this.title,
    required this.confirmLabel,
    required this.initialText,
  });

  final String title;
  final String confirmLabel;
  final String initialText;

  @override
  State<_TitlePromptDialog> createState() => _TitlePromptDialogState();
}

class _TitlePromptDialogState extends State<_TitlePromptDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialText);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(hintText: 'What needs doing?'),
        onSubmitted: (value) => Navigator.of(context).pop(value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}

/// Status strip at the bottom of the home screen: shows what sync is doing
/// and holds the switch that starts/stops it.
class _SyncStatusBar extends StatelessWidget {
  const _SyncStatusBar();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ValueListenableBuilder<SyncStatus>(
      valueListenable: syncEngine.status,
      builder: (context, status, _) {
        IconData icon;
        String text;
        if (status.running) {
          icon = Icons.cloud_outlined;
          text = 'Sync: ${status.message}${_formatTime(status.at)}';
        } else {
          icon = Icons.cloud_off_outlined;
          text = 'Sync is off (experimental)';
        }

        return Material(
          color: colors.surfaceContainerHighest,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
              child: Row(
                children: [
                  Icon(icon, size: 16, color: colors.onSurfaceVariant),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      text,
                      style: Theme.of(context).textTheme.bodySmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (status.running)
                    IconButton(
                      icon: const Icon(Icons.refresh, size: 18),
                      tooltip: 'Sync now',
                      onPressed: syncEngine.syncNow,
                    ),
                  Switch(
                    value: status.running,
                    onChanged: _onSwitchChanged,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// " · 14:03:22", or an empty string before the first sync.
  String _formatTime(DateTime? at) {
    if (at == null) return '';

    String pad(int n) => n.toString().padLeft(2, '0');
    return ' · ${pad(at.hour)}:${pad(at.minute)}:${pad(at.second)}';
  }

  void _onSwitchChanged(bool on) {
    if (on) {
      syncEngine.start();
    } else {
      syncEngine.stop();
    }
  }
}
