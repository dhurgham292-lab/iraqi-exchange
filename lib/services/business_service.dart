
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class BusinessService {
  static const String _baseUrl =
      'https://iraqi-exchange-api-test.dhurgham2014.workers.dev';

  static Future<List<Map<String, dynamic>>> getBusinesses({
    required String type,
    String? governorate,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token == null || token.isEmpty) {
      throw Exception('يرجى تسجيل الدخول أولاً');
    }

    final query = <String, String>{
      'type': type,
      if (governorate != null && governorate.isNotEmpty)
        'governorate': governorate,
    };

    final uri = Uri.parse('$_baseUrl/businesses')
        .replace(queryParameters: query);

    final response = await http.get(
      uri,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    ).timeout(const Duration(seconds: 20));

    if (response.statusCode == 401) {
      throw Exception('انتهت جلسة الدخول، يرجى تسجيل الدخول مجدداً');
    }

    if (response.statusCode != 200) {
      throw Exception('تعذر تحميل دليل المنشآت');
    }

    final decoded = jsonDecode(response.body);

    if (decoded is List) {
      return decoded
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }

    if (decoded is Map) {
      final data = decoded['businesses'] ?? decoded['data'];

      if (data is List) {
        return data
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      }
    }

    return [];
  }
}
