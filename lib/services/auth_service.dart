import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String baseUrl =
      'https://iraqi-exchange-api-test.dhurgham2014.workers.dev';

  static const String _tokenKey = 'iraqi_exchange_auth_token';

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  static Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> data,
  ) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl$path'),
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode(data),
        )
        .timeout(const Duration(seconds: 25));

    final decoded = jsonDecode(response.body);

    if (decoded is! Map) {
      throw Exception('استجابة الخادم غير صالحة');
    }

    final result = Map<String, dynamic>.from(decoded);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        result['error']?.toString() ?? 'تعذر تنفيذ الطلب',
      );
    }

    return result;
  }

  static Future<Map<String, dynamic>> login({
    required String phone,
    required String password,
  }) async {
    final result = await _post('/auth/login', {
      'phone': phone.trim(),
      'password': password,
    });

    final token = result['token']?.toString();

    if (token == null || token.isEmpty) {
      throw Exception('لم يستلم التطبيق رمز الجلسة من الخادم');
    }

    await saveToken(token);

    return result;
  }

  static Future<Map<String, dynamic>> register({
    required String fullName,
    required String phone,
    String? email,
    required String password,
    required String accountType,
  }) async {
    final result = await _post('/auth/register', {
      'full_name': fullName.trim(),
      'phone': phone.trim(),
      'email': email?.trim().isEmpty == true ? null : email?.trim(),
      'password': password,
      'account_type': accountType,
    });

    final token = result['token']?.toString();

    if (token == null || token.isEmpty) {
      throw Exception('تم إنشاء الحساب دون استلام رمز الجلسة');
    }

    await saveToken(token);

    return result;
  }

  static Future<Map<String, dynamic>> getMyAccount() async {
    final token = await getToken();

    if (token == null || token.isEmpty) {
      throw Exception('يجب تسجيل الدخول أولاً');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/auth/me'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    ).timeout(const Duration(seconds: 20));

    final decoded = jsonDecode(response.body);

    if (response.statusCode != 200 || decoded is! Map) {
      throw Exception('تعذر تحميل بيانات الحساب');
    }

    return Map<String, dynamic>.from(decoded);
  }

  static Future<void> logout() async {
    final token = await getToken();

    if (token != null && token.isNotEmpty) {
      try {
        await http.post(
          Uri.parse('$baseUrl/auth/logout'),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ).timeout(const Duration(seconds: 15));
      } catch (_) {
        // حذف الجلسة محلياً حتى عند تعذر الاتصال.
      }
    }

    await clearToken();
  }
}
