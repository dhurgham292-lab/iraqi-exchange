
import 'dart:convert';
import 'package:http/http.dart' as http;

class GoldService {
  static const String apiUrl =
      'https://api.metals.live/v1/spot';

  Future<Map<String, double>> fetchGoldPrices() async {
    final response = await http
        .get(Uri.parse(apiUrl))
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception('تعذر جلب أسعار الذهب');
    }

    final data = jsonDecode(response.body);

    if (data is! List) {
      throw Exception('بيانات الذهب غير صالحة');
    }

    double? goldPrice;

    for (final item in data) {
      if (item is Map && item['gold'] is num) {
        goldPrice = (item['gold'] as num).toDouble();
        break;
      }
    }

    if (goldPrice == null) {
      throw Exception('سعر الذهب غير متوفر حالياً');
    }

    return {
      'gold_usd_per_ounce': goldPrice,
      'gold_usd_per_gram_24k': goldPrice / 31.1034768,
      'gold_usd_per_gram_21k': goldPrice / 31.1034768 * 21 / 24,
      'gold_usd_per_gram_18k': goldPrice / 31.1034768 * 18 / 24,
    };
  }
}
