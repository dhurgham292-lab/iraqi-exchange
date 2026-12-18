
import 'dart:convert';
import 'package:http/http.dart' as http;

class GoldService {
  static const String apiUrl =
      'https://iraqi-exchange-api.dhurgham2014.workers.dev/gold';

  Future<Map<String, dynamic>> fetchGoldPrices() async {
    final response = await http
        .get(Uri.parse(apiUrl))
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception('تعذر جلب أسعار الذهب');
    }

    final data = jsonDecode(response.body);

    if (data is! Map || data['series'] is! List) {
      throw Exception('بيانات الذهب غير صالحة');
    }

    final prices = <String, dynamic>{};

    for (final item in data['series']) {
      if (item is Map &&
          item['key'] is String &&
          item['value'] is num) {
        prices[item['key'] as String] =
            (item['value'] as num).toDouble();
      }
    }

    if (prices.isEmpty) {
      throw Exception('أسعار الذهب غير متوفرة');
    }

    return prices;
  }
}
