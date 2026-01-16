import 'dart:async';
import '../../domain/ports/list_updates_stream.dart';

class MockListUpdatesStream implements ListUpdatesStream {
  final StreamController<String> _controller = StreamController.broadcast();

  // Call this to simulate an update (e.g. from Push Notification handler)
  void notifyUpdate(String listId) {
    _controller.add(listId);
  }

  @override
  Stream<String> get onListUpdated => _controller.stream;

  @override
  Future<void> connect() async {
    // Connect to MQTT broker
  }

  @override
  Future<void> disconnect() async {
    // Disconnect
  }

  @override
  Future<void> subscribeToList(String listId) async {
    // Subscribe to topic lists/$listId
  }

  @override
  Future<void> unsubscribeFromList(String listId) async {
    // Unsubscribe
  }
}
