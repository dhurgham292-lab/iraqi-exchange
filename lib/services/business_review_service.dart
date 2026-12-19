
import 'dart:convert';
import 'package:http/http.dart' as http;

import 'session_service.dart';

class BusinessReviewService {
  static const String baseUrl =
      'https://iraqi-exchange-api-test.dhurgham2014.workers.dev';

  static Future<List<Map<String, dynamic>>> getReviews(
    String businessId,
  ) async {
    final token = await SessionService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('يرجى تسجيل الدخول أولاً');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/businesses/$businessId/reviews'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 401) {
      throw Exception('انتهت جلسة الدخول');
    }

    if (response.statusCode != 200) {
      throw Exception('تعذر تحميل التقييمات');
    }

    final decoded = jsonDecode(response.body);
    final data = decoded is List
        ? decoded
        : decoded is Map
            ? decoded['reviews'] ?? decoded['data'] ?? []
            : [];

    if (data is! List) return [];

    return data
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static Future<Map<String, dynamic>> addReview({
    required String businessId,
    required int rating,
    required String comment,
  }) async {
    final token = await SessionService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('يرجى تسجيل الدخول أولاً');
    }

    if (rating < 1 || rating > 5) {
      throw Exception('التقييم يجب أن يكون من نجمة إلى خمس نجوم');
    }

    if (comment.trim().isEmpty) {
      throw Exception('يرجى كتابة تعليق التقييم');
    }

    final response = await http.post(
      Uri.parse('$baseUrl/businesses/$businessId/reviews'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'rating': rating,
        'comment': comment.trim(),
      }),
    );

    final decoded = jsonDecode(response.body);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      if (decoded is Map) {
        throw Exception(
          decoded['message'] ??
              decoded['error'] ??
              'تعذر إرسال التقييم',
        );
      }

      throw Exception('تعذر إرسال التقييم');
    }

    if (decoded is Map) {
      return Map<String, dynamic>.from(decoded);
    }

    return {'success': true};
  }
}
