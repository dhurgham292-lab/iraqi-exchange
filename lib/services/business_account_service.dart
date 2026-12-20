
import 'dart:convert';
import 'package:http/http.dart' as http;

import 'session_service.dart';

class BusinessAccountService {
  static const String baseUrl =
      'https://iraqi-exchange-api-test.dhurgham2014.workers.dev';

  static const List<String> supportedBusinessTypes = [
    'exchange',
    'gold',
    'payroll',
  ];

  static Future<Map<String, dynamic>> submitApplication({
    required String businessName,
    required String businessType,
    required String governorate,
    required String address,
    required String phone,
    String? whatsapp,
  }) async {
    final token = await SessionService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('يرجى تسجيل الدخول أولاً');
    }

    if (businessName.trim().isEmpty ||
        governorate.trim().isEmpty ||
        address.trim().isEmpty ||
        phone.trim().isEmpty) {
      throw Exception('يرجى إكمال جميع الحقول المطلوبة');
    }

    if (!supportedBusinessTypes.contains(businessType)) {
      throw Exception('نوع المنشأة غير صحيح');
    }

    final response = await http.post(
      Uri.parse('$baseUrl/businesses/apply'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'business_name': businessName.trim(),
        'business_type': businessType,
        'governorate': governorate,
        'address': address.trim(),
        'phone': phone.trim(),
        if (whatsapp != null && whatsapp.trim().isNotEmpty)
          'whatsapp': whatsapp.trim(),
      }),
    );

    dynamic decoded;

    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw Exception('استجابة غير مفهومة من الخادم');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      if (decoded is Map) {
        throw Exception(
          decoded['message']?.toString() ??
              decoded['error']?.toString() ??
              'تعذر إرسال طلب المنشأة',
        );
      }

      throw Exception('تعذر إرسال طلب المنشأة');
    }

    if (decoded is Map) {
      return Map<String, dynamic>.from(decoded);
    }

    return {'success': true};
  }

  static Future<List<Map<String, dynamic>>> myApplications() async {
    final token = await SessionService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('يرجى تسجيل الدخول أولاً');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/businesses/my'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('تعذر تحميل طلبات المنشآت');
    }

    final decoded = jsonDecode(response.body);

    final items = decoded is List
        ? decoded
        : decoded is Map
            ? decoded['businesses'] ?? decoded['data'] ?? []
            : [];

    if (items is! List) {
      return [];
    }

    return items
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }
}
