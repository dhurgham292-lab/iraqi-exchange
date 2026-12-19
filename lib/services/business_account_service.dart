
import 'dart:convert';
import 'package:http/http.dart' as http;

import 'session_service.dart';

class BusinessPriceService {
  static const String baseUrl =
      'https://iraqi-exchange-api-test.dhurgham2014.workers.dev';

  static Future<List<Map<String, dynamic>>> getMyPrices(
    String businessId,
  ) async {
    final token = await SessionService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('يرجى تسجيل الدخول أولاً');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/businesses/$businessId/prices'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 401) {
      throw Exception('انتهت جلسة الدخول');
    }

    if (response.statusCode != 200) {
      throw Exception('تعذر تحميل أسعار المنشأة');
    }

    final decoded = jsonDecode(response.body);
    final data = decoded is List
        ? decoded
        : decoded is Map
            ? decoded['prices'] ?? decoded['data'] ?? []
            : [];

    if (data is! List) return [];

    return data
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static Future<Map<String, dynamic>> updatePrice({
    required String businessId,
    required String itemType,
    required String itemName,
    required num price,
    String? currency,
  }) async {
    final token = await SessionService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('يرجى تسجيل الدخول أولاً');
    }

    if (price <= 0) {
      throw Exception('يجب إدخال سعر صحيح أكبر من صفر');
    }

    final response = await http.post(
      Uri.parse('$baseUrl/businesses/$businessId/prices'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'item_type': itemType,
        'item_name': itemName.trim(),
        'price': price,
        if (currency != null && currency.isNotEmpty)
          'currency': currency,
      }),
    );

    final decoded = jsonDecode(response.body);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      if (decoded is Map) {
        throw Exception(
          decoded['message'] ??
              decoded['error'] ??
              'تعذر تحديث السعر',
        );
      }
      throw Exception('تعذر تحديث السعر');
    }

    if (decoded is Map) {
      return Map<String, dynamic>.from(decoded);
    }

    return {'success': true};
  }
}
