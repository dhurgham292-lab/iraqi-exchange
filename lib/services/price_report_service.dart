import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'session_service.dart';

class PriceReportService {
  static const String baseUrl =
      'https://iraqi-exchange-api-test.dhurgham2014.workers.dev';

  static Future<Map<String, dynamic>> submitReport({
    required String businessId,
    required String description,
    required String receiptFileName,
    required List<int> receiptBytes,
  }) async {
    if (businessId.trim().isEmpty) {
      throw Exception('معرّف المنشأة غير صالح');
    }

    if (description.trim().isEmpty) {
      throw Exception('يرجى كتابة تفاصيل البلاغ');
    }

    if (receiptBytes.isEmpty) {
      throw Exception('يجب إرفاق فاتورة أو إيصال');
    }

    final extension = receiptFileName
        .split('.')
        .last
        .toLowerCase();

    const allowedExtensions = ['jpg', 'jpeg', 'png', 'pdf'];

    if (!allowedExtensions.contains(extension)) {
      throw Exception('نوع الملف غير مدعوم');
    }

    final token = await SessionService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('يرجى تسجيل الدخول أولاً');
    }

    final uri = Uri.parse(
      '$baseUrl/businesses/$businessId/price-reports',
    );

    final request = http.MultipartRequest('POST', uri);

    request.headers['Authorization'] = 'Bearer $token';

    request.fields['description'] = description.trim();

    final mimeType = extension == 'pdf'
        ? 'application/pdf'
        : extension == 'png'
            ? 'image/png'
            : 'image/jpeg';

    request.files.add(
      http.MultipartFile.fromBytes(
        'receipt',
        receiptBytes,
        filename: receiptFileName,
        contentType: MediaType.parse(mimeType),
      ),
    );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    dynamic decoded;

    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      decoded = {'message': response.body};
    }

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      return {'success': true, 'data': decoded};
    }

    final message = decoded is Map
        ? decoded['message']?.toString()
        : null;

    throw Exception(
      message ?? 'تعذر إرسال البلاغ (${response.statusCode})',
    );
  }
}
