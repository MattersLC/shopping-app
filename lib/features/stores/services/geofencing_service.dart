import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';
import '../domain/entities/store.dart';

class GeofencingService {
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;

  GeofencingService(this.flutterLocalNotificationsPlugin);

  Future<void> initialize() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings();
    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
    );
    await flutterLocalNotificationsPlugin.initialize(initializationSettings);
  }

  Future<void> checkProximity(Position currentPosition, List<Store> stores) async {
    for (final store in stores) {
      final distance = Geolocator.distanceBetween(
        currentPosition.latitude,
        currentPosition.longitude,
        store.latitude,
        store.longitude,
      );

      if (distance <= store.radius) {
        // Trigger notification
        await _showNotification(store);
      }
    }
  }

  Future<void> _showNotification(Store store) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
            'store_proximity_channel', 'Store Proximity',
            channelDescription: 'Notifications when near a store',
            importance: Importance.max,
            priority: Priority.high,
            ticker: 'ticker');
    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);
    await flutterLocalNotificationsPlugin.show(
        store.id.hashCode, 'Near ${store.name}', 'You are near ${store.name}. Check your shopping list!', platformChannelSpecifics,
        payload: 'store_id:${store.id}');
  }

  Future<Position> getCurrentPosition() async {
      bool serviceEnabled;
      LocationPermission permission;

      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return Future.error('Location services are disabled.');
      }

      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return Future.error('Location permissions are denied');
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        return Future.error('Location permissions are permanently denied, we cannot request permissions.');
      } 

      return await Geolocator.getCurrentPosition();
  }
}
