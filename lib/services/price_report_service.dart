
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import 'session_service.dart';

class PriceReportService {
  static const String baseUrl =
      'https://iraqi-exchange-api-test.dhurgham2014.workers.dev';

  static Future<Map<String, dynamic>> submitReport({
    required String businessId,
    required String description,
    required File receipt,
  }) async {
    final token = await SessionService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('يرجى تسجيل الدخول أولاً');
    }

    if (description.trim().isEmpty) {
      throw Exception('يرجى توضيح سبب البلاغ');
    }

    if (!await receipt.exists()) {
      throw Exception('ملف الإيصال غير موجود');
    }

    final extension = receipt.path.split('.').last.toLowerCase();

    const allowedExtensions = ['jpg', 'jpeg', 'png', 'pdf'];

    if (!allowedExtensions.contains(extension)) {
      throw Exception('المسموح: JPG أو PNG أو PDF');
    }

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/businesses/$businessId/price-reports'),
    );

    request.headers['Authorization'] = 'Bearer $token';
    request.fields['description'] = description.trim();

    final mediaType = extension == 'pdf'
        ? MediaType('application', 'pdf')
        : MediaType('image', extension == 'jpg' ? 'jpeg' : extension);

    request.files.add(
      await http.MultipartFile.fromPath(
        'receipt',
        receipt.path,
        contentType: mediaType,
      ),
    );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    Map<String, dynamic> data = {};

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map) {
        data = Map<String, dynamic>.from(decoded);
      }
    } catch (_) {
      // التعامل مع الاستجابة غير النصية أدناه.
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        data['message']?.toString() ??
            data['error']?.toString() ??
            'تعذر إرسال البلاغ',
      );
    }

    return data;
  }
}
