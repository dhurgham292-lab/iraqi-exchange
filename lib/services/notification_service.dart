
import 'dart:convert';
import 'package:http/http.dart' as http;

import 'session_service.dart';

class NotificationService {
  static const String baseUrl =
      'https://iraqi-exchange-api-test.dhurgham2014.workers.dev';

  static Future<List<Map<String, dynamic>>> getNotifications({
    int limit = 100,
  }) async {
    final token = await SessionService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('يرجى تسجيل الدخول أولاً');
    }

    final uri = Uri.parse('$baseUrl/notifications').replace(
      queryParameters: {'limit': limit.toString()},
    );

    final response = await http.get(
      uri,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 401) {
      throw Exception('انتهت جلسة الدخول');
    }

    if (response.statusCode != 200) {
      throw Exception('تعذر تحميل الإشعارات');
    }

    final decoded = jsonDecode(response.body);
    final data = decoded is List
        ? decoded
        : decoded is Map
            ? decoded['notifications'] ?? decoded['data'] ?? []
            : [];

    if (data is! List) return [];

    return data
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static Future<void> markAsRead(String notificationId) async {
    await _send(
      'PATCH',
      '/notifications/$notificationId/read',
    );
  }

  static Future<void> markAllAsRead() async {
    await _send(
      'PATCH',
      '/notifications/read-all',
    );
  }

  static Future<void> _send(String method, String path) async {
    final token = await SessionService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('يرجى تسجيل الدخول أولاً');
    }

    final response = await http.patch(
      Uri.parse('$baseUrl$path'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('تعذر تحديث الإشعار');
    }
  }
}
