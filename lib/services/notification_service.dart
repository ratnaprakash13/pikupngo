import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'auth_service.dart';

class NotificationService {
  static Map<String, String> get _headers {
    final headers = {
      'Content-Type': 'application/json',
    };
    if (AuthService.token != null) {
      headers['Authorization'] = 'Bearer ${AuthService.token}';
    }
    return headers;
  }

  // Get notifications for user
  static Future<List<dynamic>> getNotifications(int userId) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/api/notifications/user/$userId');
    try {
      final response = await http.get(url, headers: _headers);
      if (response.statusCode == 200) {
        return json.decode(response.body) as List<dynamic>;
      } else {
        print('Failed to get notifications: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Get notifications error: $e');
    }
    return [];
  }

  // Mark specific notification as read
  static Future<bool> markAsRead(int id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/api/notifications/read/$id');
    try {
      final response = await http.post(url, headers: _headers);
      if (response.statusCode == 200) {
        return true;
      } else {
        print('Failed to mark notification as read: ${response.statusCode}');
      }
    } catch (e) {
      print('Mark as read error: $e');
    }
    return false;
  }

  // Mark all notifications as read for user
  static Future<bool> markAllAsRead(int userId) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/api/notifications/read-all/$userId');
    try {
      final response = await http.post(url, headers: _headers);
      if (response.statusCode == 200) {
        return true;
      } else {
        print('Failed to mark all notifications as read: ${response.statusCode}');
      }
    } catch (e) {
      print('Mark all as read error: $e');
    }
    return false;
  }
}
