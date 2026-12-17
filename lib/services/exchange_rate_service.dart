
import 'dart:convert';
import 'package:http/http.dart' as http;

class ExchangeRateService {
  static const String baseUrl =
      'https://open.er-api.com/v6/latest/USD';

  Future<Map<String, dynamic>> fetchRates() async {
    final uri = Uri.parse(baseUrl);

    final response = await http
        .get(uri)
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception('تعذر الاتصال بمصدر أسعار العملات');
    }

    final data = jsonDecode(response.body);

    if (data is! Map<String, dynamic> ||
        data['result'] != 'success' ||
        data['rates'] is! Map) {
      throw Exception('بيانات أسعار العملات غير صالحة');
    }

    return Map<String, dynamic>.from(data['rates']);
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
