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
  CurrencyInfo(code: 'JOD', name: 'الدينار الأردني'),
  CurrencyInfo(code: 'EGP', name: 'الجنيه المصري'),
  CurrencyInfo(code: 'CHF', name: 'الفرنك السويسري'),
  CurrencyInfo(code: 'CAD', name: 'الدولار الكندي'),
  CurrencyInfo(code: 'AUD', name: 'الدولار الأسترالي'),
  CurrencyInfo(code: 'JPY', name: 'الين الياباني'),
  CurrencyInfo(code: 'CNY', name: 'اليوان الصيني'),
  CurrencyInfo(code: 'INR', name: 'الروبية الهندية'),
];
