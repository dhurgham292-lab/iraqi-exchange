
class CurrencyConverter {
  double convert({
    required double amount,
    required String fromCurrency,
    required String toCurrency,
    required Map<String, dynamic> rates,
  }) {
    if (amount < 0) {
      throw ArgumentError('المبلغ لا يمكن أن يكون سالباً');
    }

    final from = fromCurrency.toUpperCase();
    final to = toCurrency.toUpperCase();

    final fromRate = from == 'USD' ? 1.0 : rates[from];
    final toRate = to == 'USD' ? 1.0 : rates[to];

    if (fromRate is! num || toRate is! num) {
      throw Exception('سعر إحدى العملتين غير متوفر');
    }

    if (fromRate <= 0 || toRate <= 0) {
      throw Exception('سعر العملة غير صالح');
    }

    return amount / fromRate * toRate;
  }
}
