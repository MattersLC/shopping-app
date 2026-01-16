
abstract class ListUpdatesStream {
  Stream<String> get onListUpdated; // Emits listId that was updated
  Future<void> connect();
  Future<void> subscribeToList(String listId);
  Future<void> unsubscribeFromList(String listId);
  Future<void> disconnect();
}
