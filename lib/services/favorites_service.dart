
import 'dart:convert';
import 'package:http/http.dart' as http;

import 'session_service.dart';

class FavoritesService {
  static const String baseUrl =
      'https://iraqi-exchange-api-test.dhurgham2014.workers.dev';

  static const int maxFavorites = 3;

  static Future<List<Map<String, dynamic>>> getFavorites() async {
    final token = await SessionService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('يرجى تسجيل الدخول أولاً');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/favorites'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('تعذر تحميل المفضلة');
    }

    final decoded = jsonDecode(response.body);
    final data = decoded is List
        ? decoded
        : decoded is Map
            ? decoded['favorites'] ?? decoded['data'] ?? []
            : [];

    if (data is! List) return [];

    return data
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static Future<void> addFavorite(String businessId) async {
    final favorites = await getFavorites();

    if (favorites.any(
      (item) => item['business_id']?.toString() == businessId,
    )) {
      return;
    }

    if (favorites.length >= maxFavorites) {
      throw Exception('يمكنك إضافة 3 منشآت فقط إلى المفضلة');
    }

    await _send(
      'POST',
      '/favorites',
      {'business_id': businessId},
    );
  }

  static Future<void> removeFavorite(String businessId) async {
    await _send(
      'DELETE',
      '/favorites/$businessId',
      null,
    );
  }

  static Future<void> _send(
    String method,
    String path,
    Map<String, dynamic>? body,
  ) async {
    final token = await SessionService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('يرجى تسجيل الدخول أولاً');
    }

    final uri = Uri.parse('$baseUrl$path');

    late http.Response response;

    final headers = {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
      if (body != null) 'Content-Type': 'application/json',
    };

    if (method == 'POST') {
      response = await http.post(
        uri,
        headers: headers,
        body: jsonEncode(body),
      );
    } else {
      response = await http.delete(
        uri,
        headers: headers,
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('تعذر تحديث قائمة المفضلة');
    }
  }
}
