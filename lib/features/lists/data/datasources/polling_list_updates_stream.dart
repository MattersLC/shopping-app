import 'dart:async';
import '../../domain/ports/list_updates_stream.dart';

class PollingListUpdatesStream implements ListUpdatesStream {
  final StreamController<String> _controller = StreamController.broadcast();
  Timer? _timer;
  final Set<String> _activeLists = {};
  static const Duration _pollingInterval = Duration(seconds: 5);

  void _startPolling() {
    _timer?.cancel();
    _timer = Timer.periodic(_pollingInterval, (timer) {
      if (_activeLists.isNotEmpty) {
        for (final listId in _activeLists) {
          _controller.add(listId);
        }
      }
    });
  }

  void _stopPolling() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  Stream<String> get onListUpdated => _controller.stream;

  @override
  Future<void> connect() async {
    // No explicit connection needed for polling, but could ensure timer is ready.
  }

  @override
  Future<void> disconnect() async {
    _stopPolling();
    _activeLists.clear();
  }

  @override
  Future<void> subscribeToList(String listId) async {
    _activeLists.add(listId);
    if (_timer == null || !_timer!.isActive) {
      _startPolling();
    }
  }

  @override
  Future<void> unsubscribeFromList(String listId) async {
    _activeLists.remove(listId);
    if (_activeLists.isEmpty) {
      _stopPolling();
    }
  }
}
