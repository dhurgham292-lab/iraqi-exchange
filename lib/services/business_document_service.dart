
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import 'session_service.dart';

class BusinessDocumentService {
  static const String _baseUrl =
      'https://iraqi-exchange-api-test.dhurgham2014.workers.dev';

  Future<Map<String, String>> _headers() async {
    final token = await SessionService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('يرجى تسجيل الدخول أولاً');
    }

    return {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    };
  }

  /// رفع وثيقة للمنشأة
  Future<void> uploadDocument({
    required String businessId,
    required String documentType,
    required String fileName,
    required List<int> fileBytes,
  }) async {
    if (fileBytes.isEmpty) {
      throw Exception('الملف المحدد فارغ');
    }

    if (fileBytes.length > 10 * 1024 * 1024) {
      throw Exception('حجم الملف يتجاوز 10 ميغابايت');
    }

    final uri = Uri.parse(
      '$_baseUrl/businesses/$businessId/documents',
    );

    final request = http.MultipartRequest('POST', uri);
    request.headers.addAll(await _headers());

    request.fields['document_type'] = documentType;

    final extension = fileName.split('.').last.toLowerCase();

    final mimeType = switch (extension) {
      'jpg' || 'jpeg' => MediaType('image', 'jpeg'),
      'png' => MediaType('image', 'png'),
      'pdf' => MediaType('application', 'pdf'),
      _ => throw Exception('نوع الملف غير مدعوم'),
    };

    request.files.add(
      http.MultipartFile.fromBytes(
        'document',
        fileBytes,
        filename: fileName,
        contentType: mimeType,
      ),
    );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(_errorMessage(response));
    }
  }

  /// جلب وثائق المنشأة
  Future<List<dynamic>> getMyDocuments(String businessId) async {
    final uri = Uri.parse(
      '$_baseUrl/businesses/$businessId/documents',
    );

    final response = await http.get(
      uri,
      headers: await _headers(),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(_errorMessage(response));
    }

    final decoded = jsonDecode(response.body);

    if (decoded is List) {
      return decoded;
    }

    if (decoded is Map<String, dynamic>) {
      final documents = decoded['documents'] ?? decoded['data'];

      if (documents is List) {
        return documents;
      }
    }

    return [];
  }

  String _errorMessage(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);

      if (decoded is Map<String, dynamic>) {
        return decoded['message']?.toString() ??
            decoded['error']?.toString() ??
            'حدث خطأ أثناء تنفيذ الطلب';
      }
    } catch (_) {
      // استخدام رسالة عامة إذا لم تكن الاستجابة JSON.
    }

    return 'فشل الطلب، رمز الاستجابة: ${response.statusCode}';
  }
}
