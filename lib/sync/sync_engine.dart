import 'dart:async';

import 'package:flutter/foundation.dart';

/// A snapshot of what sync is doing, for the UI.
@immutable
class SyncStatus {
  const SyncStatus({required this.running, required this.message, this.at});

  final bool running;
  final String message;

  /// When [message] was produced. Null before the first sync.
  final DateTime? at;
}

/// Base sync engine: scheduling and status plumbing are done here.
/// Subclasses implement [performSync] — one sync pass.
abstract class SyncEngine {
  static const _interval = Duration(seconds: 15);

  Timer? _timer;
  bool _busy = false;

  final ValueNotifier<SyncStatus> _status = ValueNotifier(
    const SyncStatus(running: false, message: 'never synced'),
  );

  /// Observable status for the UI.
  ValueListenable<SyncStatus> get status => _status;

  bool get isRunning => _timer != null;

  void start() {
    if (_timer != null) return;
    _timer = Timer.periodic(_interval, (_) => syncNow());
    syncNow();
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    report('sync is off');
  }

  Future<void> syncNow() async {
    if (_busy) return; // a sync is already in flight
    _busy = true;
    report('syncing...');
    try {
      await performSync();
    } catch (e) {
      // Mobile networks are flaky; the next tick will catch up.
      report('failed: $e');
    } finally {
      _busy = false;
    }
  }

  /// One sync pass. Report progress via [report].
  @protected
  Future<void> performSync();

  @protected
  void report(String message) {
    _status.value = SyncStatus(
      running: isRunning,
      message: message,
      at: DateTime.now(),
    );
  }
}
