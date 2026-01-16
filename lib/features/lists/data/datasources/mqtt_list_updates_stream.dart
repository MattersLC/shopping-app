import 'dart:async';
import 'dart:convert';

import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

import '../../../../core/network/api_contract.dart';
import '../../domain/ports/list_updates_stream.dart';

/// Optional: richer event than only listId.
class ListUpdateEvent {
  final String type; // e.g. ITEM_BOUGHT, ITEM_ADDED...
  final String listId;
  final String? itemId;
  final DateTime occurredOn;
  final int? version;

  ListUpdateEvent({
    required this.type,
    required this.listId,
    required this.occurredOn,
    this.itemId,
    this.version,
  });

  factory ListUpdateEvent.fromJson(Map<String, dynamic> json) {
    return ListUpdateEvent(
      type: (json['type'] ?? 'UNKNOWN').toString(),
      listId: json['listId'].toString(),
      itemId: json['itemId']?.toString(),
      occurredOn: DateTime.tryParse(json['occurredOn']?.toString() ?? '') ?? DateTime.now(),
      version: json['version'] is int ? json['version'] as int : int.tryParse('${json['version']}'),
    );
  }
}

/// Emits a stream of list updates.
/// - Single MQTT connection
/// - Subscribes/unsubscribes per list topic: shopping/lists/{listId}/events
/// - Re-subscribes on reconnect
/// - Debounces events per list so BLoC can refresh efficiently
class MqttListUpdatesStream implements ListUpdatesStream {
  final StreamController<String> _controller = StreamController.broadcast();

  // If you want richer events, use:
  // final StreamController<ListUpdateEvent> _eventController = StreamController.broadcast();

  MqttServerClient? _client;

  final Set<String> _subscribedLists = {};
  final Map<String, Timer> _debounceTimersByList = {};

  // Debounce window for repeated updates on same list
  final Duration _debounce = const Duration(milliseconds: 500);

  String? _clientId;
  bool _connecting = false;

  @override
  Stream<String> get onListUpdated => _controller.stream;

  // If you want richer events:
  // Stream<ListUpdateEvent> get onListUpdatedEvent => _eventController.stream;

  String _topicForList(String listId) => 'shopping/lists/$listId/events';

  bool get _isConnected =>
      _client != null && _client!.connectionStatus?.state == MqttConnectionState.connected;

  @override
  Future<void> connect() async {
    if (_isConnected || _connecting) return;

    _connecting = true;
    try {
      _clientId ??= 'flutter_client_${DateTime.now().millisecondsSinceEpoch}';

      final client = MqttServerClient(ApiConstants.mqttBroker, _clientId!);
      _client = client;

      client.port = ApiConstants.mqttPort;
      client.keepAlivePeriod = 20;

      client.autoReconnect = true;
      client.resubscribeOnAutoReconnect = true; // supported by mqtt_client recent versions

      client.logging(on: false);

      client.onConnected = _onConnected;
      client.onDisconnected = _onDisconnected;
      client.onSubscribed = _onSubscribed;

      // More resilient timeouts
      client.connectTimeoutPeriod = 5000;

      final connMess = MqttConnectMessage()
          .withClientIdentifier(_clientId!)
          .startClean() // clean session (fine for this use case)
          .withWillQos(MqttQos.atLeastOnce);

      client.connectionMessage = connMess;

      print('MQTT: Connecting to broker ${ApiConstants.mqttBroker}:${ApiConstants.mqttPort} with clientId=$_clientId ...');
      await client.connect();

      if (_isConnected) {
        print('MQTT: Connected');

        // Listen to updates
        client.updates?.listen(_onMessageBatchReceived);
      } else {
        print('MQTT: Connection failed - status ${client.connectionStatus}');
        client.disconnect();
      }
    } catch (e) {
      print('MQTT: Exception during connect - $e');
      _client?.disconnect();
    } finally {
      _connecting = false;
    }
  }

  void _onMessageBatchReceived(List<MqttReceivedMessage<MqttMessage?>>? messages) {
    if (messages == null || messages.isEmpty) return;

    for (final received in messages) {
      final payloadMsg = received.payload;
      if (payloadMsg is! MqttPublishMessage) continue;

      final payload =
          MqttPublishPayload.bytesToStringAsString(payloadMsg.payload.message);

      try {
        final json = jsonDecode(payload);
        if (json is! Map<String, dynamic>) continue;

        // Expecting {type,listId,itemId?,occurredOn,version?}
        if (!json.containsKey('listId')) continue;

        final event = ListUpdateEvent.fromJson(json);

        // Only handle events for lists we care about (should match topic anyway)
        if (!_subscribedLists.contains(event.listId)) {
          // Could happen if message arrives late while unsubscribing.
          continue;
        }

        print('MQTT: Event received type=${event.type} list=${event.listId} item=${event.itemId} version=${event.version}');

        // Emit debounced list refresh
        _debouncedEmitListId(event.listId);

        // If you want richer events:
        // _eventController.add(event);
      } catch (e) {
        print('MQTT: Error parsing message: $e');
      }
    }
  }

  void _debouncedEmitListId(String listId) {
    _debounceTimersByList[listId]?.cancel();
    _debounceTimersByList[listId] = Timer(_debounce, () {
      if (_subscribedLists.contains(listId)) {
        _controller.add(listId);
      }
    });
  }

  @override
  Future<void> subscribeToList(String listId) async {
    _subscribedLists.add(listId);

    // Ensure connected
    if (!_isConnected) {
      await connect();
    }

    if (_isConnected) {
      final topic = _topicForList(listId);
      print('MQTT: Subscribing to $topic');
      _client!.subscribe(topic, MqttQos.atLeastOnce);
    }
  }

  @override
  Future<void> unsubscribeFromList(String listId) async {
    _subscribedLists.remove(listId);

    // cancel pending debounce for that list
    _debounceTimersByList[listId]?.cancel();
    _debounceTimersByList.remove(listId);

    if (_isConnected) {
      final topic = _topicForList(listId);
      print('MQTT: Unsubscribing from $topic');
      _client!.unsubscribe(topic);
    }

    // Optional: disconnect when no lists are subscribed
    // if (_subscribedLists.isEmpty) await disconnect();
  }

  void _onConnected() {
    print('MQTT: Connected callback');

    // Subscribe to all currently tracked lists after (re)connect
    if (_client == null) return;
    for (final listId in _subscribedLists) {
      final topic = _topicForList(listId);
      _client!.subscribe(topic, MqttQos.atLeastOnce);
    }
  }

  void _onDisconnected() {
    print('MQTT: Disconnected callback');
  }

  void _onSubscribed(String topic) {
    print('MQTT: Subscribed to $topic');
  }

  @override
  Future<void> disconnect() async {
    try {
      _client?.disconnect();
    } catch (_) {}
  }

  /// Call this from your DI / BLoC dispose lifecycle.
  Future<void> dispose() async {
    for (final t in _debounceTimersByList.values) {
      t.cancel();
    }
    _debounceTimersByList.clear();

    await disconnect();

    await _controller.close();
    // await _eventController.close();
  }
}
