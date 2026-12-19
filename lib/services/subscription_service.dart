
import 'dart:convert';
import 'package:http/http.dart' as http;

import 'session_service.dart';

class SubscriptionService {
  static const String baseUrl =
      'https://iraqi-exchange-api-test.dhurgham2014.workers.dev';

  static const Map<String, Map<String, dynamic>> plans = {
    'basic': {
      'name': 'العادية',
      'monthly': 7,
      'annual': 60,
      'trialDays': 10,
    },
    'premium': {
      'name': 'المميزة',
      'monthly': 15,
      'annual': 130,
      'trialDays': 10,
    },
  };

  static Future<Map<String, dynamic>> getSubscription(
    String businessId,
  ) async {
    final token = await _token();

    final response = await http.get(
      Uri.parse('$baseUrl/businesses/$businessId/subscription'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    return _decode(response, 'تعذر تحميل بيانات الاشتراك');
  }

  static Future<Map<String, dynamic>> startTrial(
    String businessId,
  ) async {
    return _post(
      '/businesses/$businessId/subscription/trial',
      {},
    );
  }

  static Future<Map<String, dynamic>> requestSubscription({
    required String businessId,
    required String plan,
    required String period,
  }) async {
    if (!plans.containsKey(plan)) {
      throw Exception('خطة الاشتراك غير صحيحة');
    }

    if (period != 'monthly' && period != 'annual') {
      throw Exception('مدة الاشتراك غير صحيحة');
    }

    return _post(
      '/businesses/$businessId/subscription',
      {
        'plan': plan,
        'period': period,
      },
    );
  }

  static Future<String> _token() async {
    final token = await SessionService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('يرجى تسجيل الدخول أولاً');
    }

    return token;
  }

  static Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final token = await _token();

    final response = await http.post(
      Uri.parse('$baseUrl$path'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );

    return _decode(response, 'تعذر تنفيذ طلب الاشتراك');
  }

  static Map<String, dynamic> _decode(
    http.Response response,
    String errorMessage,
  ) {
    Map<String, dynamic> data = {};

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map) {
        data = Map<String, dynamic>.from(decoded);
      }
    } catch (_) {
      // الاستجابة ليست JSON.
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        data['message']?.toString() ??
            data['error']?.toString() ??
            errorMessage,
      );
    }

    return data;
  }
}
