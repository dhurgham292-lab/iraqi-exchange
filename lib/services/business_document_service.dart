
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import 'session_service.dart';

class BusinessDocumentService {
  static const String baseUrl =
      'https://iraqi-exchange-api-test.dhurgham2014.workers.dev';

  static Future<Map<String, dynamic>> uploadDocument({
    required String businessId,
    required File document,
    required String documentType,
  }) async {
    final token = await _getToken();

    if (!await document.exists()) {
      throw Exception('الملف المحدد غير موجود');
    }

    final extension = document.path.split('.').last.toLowerCase();

    const allowed = ['jpg', 'jpeg', 'png', 'pdf'];

    if (!allowed.contains(extension)) {
      throw Exception('صيغة الملف غير مدعومة');
    }

    final length = await document.length();

    if (length > 10 * 1024 * 1024) {
      throw Exception('حجم الملف يجب ألا يتجاوز 10 ميغابايت');
    }

    final mediaType = extension == 'pdf'
        ? MediaType('application', 'pdf')
        : MediaType('image', extension == 'jpg' ? 'jpeg' : extension);

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/businesses/$businessId/documents'),
    );

    request.headers['Authorization'] = 'Bearer $token';
    request.fields['document_type'] = documentType;

    request.files.add(
      await http.MultipartFile.fromPath(
        'document',
        document.path,
        contentType: mediaType,
      ),
    );

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    return _decode(response, 'تعذر رفع الوثيقة');
  }

  static Future<List<Map<String, dynamic>>> getMyDocuments(
    String businessId,
  ) async {
    final token = await _getToken();

    final response = await http.get(
      Uri.parse('$baseUrl/businesses/$businessId/documents'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final data = _decode(response, 'تعذر تحميل الوثائق');

    final documents = data['documents'] ?? data['data'] ?? [];

    if (documents is! List) return [];

    return documents
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static Future<String> _getToken() async {
    final token = await SessionService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('يرجى تسجيل الدخول أولاً');
    }

    return token;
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
      // استجابة غير JSON.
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
