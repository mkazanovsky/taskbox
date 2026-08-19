import '../data/todo_repository.dart';
import 'mock_api_client.dart';
import 'sync_engine.dart';
import 'todo_api.dart';

/// The todo sync engine. Never finished.
///
/// TODO(rk): implement [performSync].
class TodoSyncEngine extends SyncEngine {
  TodoSyncEngine(this.repository, this.api);

  final TodoRepository repository;
  final TodoApi api;

  @override
  Future<void> performSync() async {
    throw UnimplementedError('not implemented yet');
  }
}

/// App-wide instance. Off by default — started with the switch on the home
/// screen status bar.
final syncEngine = TodoSyncEngine(TodoRepository.instance, MockApiClient.instance);
