import 'dart:convert';
import 'package:http/http.dart' as http;

import 'session_service.dart';

class BusinessPriceHistoryService {
  static const String baseUrl =
      'https://iraqi-exchange-api-test.dhurgham2014.workers.dev';

  static Future<List<Map<String, dynamic>>> getHistory({
    required String businessId,
    int limit = 100,
  }) async {
    final token = await SessionService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('يرجى تسجيل الدخول أولاً');
    }

    final uri = Uri.parse(
      '$baseUrl/businesses/$businessId/prices/history',
    ).replace(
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
      throw Exception('تعذر تحميل سجل الأسعار');
    }

    final decoded = jsonDecode(response.body);

    final data = decoded is List
        ? decoded
        : decoded is Map
            ? decoded['history'] ?? decoded['data'] ?? []
            : [];

    if (data is! List) return [];

    return data
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }
}
