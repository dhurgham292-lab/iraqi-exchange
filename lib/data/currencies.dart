
class CurrencyInfo {
  final String code;
  final String name;

  const CurrencyInfo({
    required this.code,
    required this.name,
  });
}

const List<CurrencyInfo> supportedCurrencies = [
  CurrencyInfo(code: 'USD', name: 'الدولار الأمريكي'),
  CurrencyInfo(code: 'IQD', name: 'الدينار العراقي'),
  CurrencyInfo(code: 'EUR', name: 'اليورو'),
  CurrencyInfo(code: 'GBP', name: 'الجنيه الإسترليني'),
  CurrencyInfo(code: 'TRY', name: 'الليرة التركية'),
  CurrencyInfo(code: 'SAR', name: 'الريال السعودي'),
  CurrencyInfo(code: 'AED', name: 'الدرهم الإماراتي'),
  CurrencyInfo(code: 'KWD', name: 'الدينار الكويتي'),
  CurrencyInfo(code: 'JPY', name: 'الين الياباني'),
  CurrencyInfo(code: 'CNY', name: 'اليوان الصيني'),
];
