class ExchangeRate {
  final String currencyCode;
  final String currencyName;
  final double rate;
  final double? buyPrice;
  final double? sellPrice;

  const ExchangeRate({
    required this.currencyCode,
    required this.currencyName,
    required this.rate,
    this.buyPrice,
    this.sellPrice,
  });

  factory ExchangeRate.fromJson(
    String code,
    double value,
  ) {
    return ExchangeRate(
      currencyCode: code,
      currencyName: code,
      rate: value,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currencyCode': currencyCode,
      'currencyName': currencyName,
      'rate': rate,
      'buyPrice': buyPrice,
      'sellPrice': sellPrice,
    };
  }
}

