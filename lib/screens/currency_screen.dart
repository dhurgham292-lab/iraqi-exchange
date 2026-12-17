
import 'package:flutter/material.dart';
import '../services/exchange_rate_service.dart';

class CurrencyScreen extends StatefulWidget {
  const CurrencyScreen({super.key});

  @override
  State<CurrencyScreen> createState() => _CurrencyScreenState();
}

class _CurrencyScreenState extends State<CurrencyScreen> {
  final ExchangeRateService _service = ExchangeRateService();

  Map<String, dynamic> _rates = {};
  bool _loading = true;
  String? _error;
  DateTime? _lastUpdate;

  final Map<String, String> _names = {
    'USD': 'الدولار الأمريكي',
    'IQD': 'الدينار العراقي',
    'EUR': 'اليورو',
    'GBP': 'الجنيه الإسترليني',
    'TRY': 'الليرة التركية',
    'SAR': 'الريال السعودي',
    'AED': 'الدرهم الإماراتي',
    'KWD': 'الدينار الكويتي',
    'EGP': 'الجنيه المصري',
    'CHF': 'الفرنك السويسري',
    'CAD': 'الدولار الكندي',
    'AUD': 'الدولار الأسترالي',
    'JPY': 'الين الياباني',
    'CNY': 'اليوان الصيني',
    'INR': 'الروبية الهندية',
  };

  @override
  void initState() {
    super.initState();
    _loadRates();
  }

  Future<void> _loadRates() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await _service.fetchRates();

      if (!mounted) return;

      setState(() {
        _rates = result;
        _lastUpdate = DateTime.now();
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'تعذر تحميل أسعار العملات. حاول مرة أخرى.';
        _loading = false;
      });
    }
  }

  String _formatRate(dynamic value) {
    if (value is! num) return 'غير متوفر';

    return value.toStringAsFixed(4);
  }

  @override
  Widget build(BuildContext context) {
    final currencies = _names.keys.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('أسعار العملات'),
        actions: [
          IconButton(
            onPressed: _loading ? null : _loadRates,
            icon: const Icon(Icons.refresh),
            tooltip: 'تحديث الأسعار',
          ),
        ],
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: _loading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : _error != null
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.cloud_off,
                          size: 48,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 12),
                        Text(_error!),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _loadRates,
                          child: const Text('إعادة المحاولة'),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadRates,
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Card(
                          color: const Color(0xFF123D30),
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'أسعار الصرف العالمية',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 19,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'الأسعار معروضة مقابل دولار أمريكي واحد',
                                  style: TextStyle(
                                    color: Colors.white70,
                                  ),
                                ),
                                if (_lastUpdate != null) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    'آخر تحديث: ${_lastUpdate!.hour.toString().padLeft(2, '0')}:${_lastUpdate!.minute.toString().padLeft(2, '0')}',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...currencies.map((code) {
                          final value = _rates[code];

                          return Card(
                            color: Colors.white,
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor:
                                    const Color(0xFF16865B)
                                        .withValues(alpha: 0.12),
                                child: Text(
                                  code,
                                  style: const TextStyle(
                                    color: Color(0xFF16865B),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                              title: Text(
                                _names[code]!,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(code),
                              trailing: Text(
                                _formatRate(value),
                                style: const TextStyle(
                                  color: Color(0xFF123D30),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
      ),
    );
  }
}
