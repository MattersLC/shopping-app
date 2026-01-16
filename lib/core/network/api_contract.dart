import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConstants {
  static String get baseUrl => dotenv.get('API_BASE_URL', fallback: 'http://192.168.3.57:8080/api');
  static String get mqttBroker => dotenv.get('MQTT_BROKER', fallback: '192.168.3.57');
  static int get mqttPort => int.tryParse(dotenv.get('MQTT_PORT', fallback: '1883')) ?? 1883;

  // Auth
  static const String login = '/auth/login';
  static const String register = '/auth/register';

  // Lists
  static const String lists = '/lists';
  //static String joinList(String inviteCode) => '/lists/join/$inviteCode';
  static const String joinList = '/lists/join';
  static String listDetail(String listId) => '/lists/$listId';
  static String listItems(String listId) => '/lists/$listId/items';
  
  // Items
  static String updateItem(String listId, String itemId) => '/lists/$listId/items/$itemId';
  static String markBought(String listId, String itemId) => '/lists/$listId/items/$itemId/bought';
  static String markUnbought(String listId, String itemId) => '/lists/$listId/items/$itemId/unbought';
}
