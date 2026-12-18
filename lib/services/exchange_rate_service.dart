
import 'dart:convert';
import 'package:http/http.dart' as http;

class ExchangeRateService {
  static const String baseUrl =
      'https://iraqi-exchange-api-test.dhurgham2014.workers.dev';

  Future<Map<String, dynamic>> fetchRates() async {
    final responses = await Future.wait([
      http.get(Uri.parse('$baseUrl/rates')),
      http.get(Uri.parse('$baseUrl/rate/USD/IQD')),
    ]).timeout(const Duration(seconds: 20));

    if (responses[0].statusCode != 200 ||
        responses[1].statusCode != 200) {
      throw Exception('تعذر تحميل أسعار العملات');
    }

    final globalData = jsonDecode(responses[0].body);
    final dollarData = jsonDecode(responses[1].body);

    if (globalData is! Map ||
        globalData['currencies'] is! List ||
        dollarData is! Map ||
        dollarData['rate'] is! num ||
        dollarData['providers'] is! List ||
        (dollarData['providers'] as List).isEmpty) {
      throw Exception('بيانات الأسعار غير صالحة');
    }

    final provider = dollarData['providers'][0];

    if (provider is! Map ||
        provider['bid'] is! num ||
        provider['ask'] is! num) {
      throw Exception('بيانات شراء وبيع الدولار غير صالحة');
    }

    final rates = <String, dynamic>{
      'IQD': 1.0,
      'USD': (dollarData['rate'] as num).toDouble(),
      'USD_BUY': (provider['bid'] as num).toDouble(),
      'USD_SELL': (provider['ask'] as num).toDouble(),
    };

    for (final item in globalData['currencies']) {
      if (item is Map &&
          item['code'] is String &&
          item['rate'] is num) {
        rates[item['code'] as String] =
            (item['rate'] as num).toDouble();
      }
    }

    return rates;
  }

  Future<double> getCurrencyRate(String currency) async {
    final rates = await fetchRates();
    final value = rates[currency.toUpperCase()];

    if (value is! num) {
      throw Exception('العملة غير متوفرة');
    }

    return value.toDouble();
  }
}
