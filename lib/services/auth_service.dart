
import 'dart:convert';
import 'package:http/http.dart' as http;

import 'session_service.dart';

class AuthService {
  static const String baseUrl =
      'https://iraqi-exchange-api-test.dhurgham2014.workers.dev';

  static Future<Map<String, dynamic>> login({
    required String phone,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'phone': phone.trim(),
        'password': password,
      }),
    );

    return _handleAuthResponse(response, phone: phone);
  }

  static Future<Map<String, dynamic>> register({
    required String fullName,
    required String phone,
    String? email,
    required String password,
    String accountType = 'user',
  }) async {
    if (password.length < 10) {
      throw Exception('كلمة المرور يجب أن تكون 10 أحرف على الأقل');
    }

    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'full_name': fullName.trim(),
        'phone': phone.trim(),
        if (email != null && email.trim().isNotEmpty)
          'email': email.trim(),
        'password': password,
        'account_type': accountType,
      }),
    );

    return _handleAuthResponse(response, phone: phone);
  }

  static Future<Map<String, dynamic>> _handleAuthResponse(
    http.Response response, {
    required String phone,
  }) async {
    Map<String, dynamic> data;

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map) {
        throw Exception();
      }
      data = Map<String, dynamic>.from(decoded);
    } catch (_) {
      throw Exception('استجابة غير مفهومة من الخادم');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        data['error']?.toString() ??
            data['message']?.toString() ??
            'تعذر تسجيل الدخول أو إنشاء الحساب',
      );
    }

    final token = data['token'] ??
        data['access_token'] ??
        (data['session'] is Map
            ? data['session']['token']
            : null);

    if (token == null || token.toString().isEmpty) {
      throw Exception('لم يرسل الخادم رمز الجلسة');
    }

    final user = data['user'] is Map
        ? Map<String, dynamic>.from(data['user'])
        : <String, dynamic>{};

    await SessionService.saveSession(
      token: token.toString(),
      name: (user['full_name'] ?? user['name'])?.toString(),
      phone: (user['phone'] ?? phone).toString(),
      role: user['role']?.toString(),
    );

    return {
      'success': true,
      'token': token.toString(),
      'user': user,
    };
  }

  static Future<Map<String, dynamic>> currentUser() async {
    final token = await SessionService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('لا توجد جلسة دخول');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/auth/me'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 401) {
      await SessionService.clearSession();
      throw Exception('انتهت جلسة الدخول، يرجى تسجيل الدخول مجدداً');
    }

    if (response.statusCode != 200) {
      throw Exception('تعذر جلب بيانات الحساب');
    }

    final decoded = jsonDecode(response.body);

    if (decoded is Map) {
      return Map<String, dynamic>.from(decoded);
    }

    throw Exception('بيانات الحساب غير صحيحة');
  }

  static Future<void> logout() async {
    final token = await SessionService.getToken();

    try {
      if (token != null && token.isNotEmpty) {
        await http.post(
          Uri.parse('$baseUrl/auth/logout'),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        );
      }
    } finally {
      await SessionService.clearSession();
    }
  }
}
