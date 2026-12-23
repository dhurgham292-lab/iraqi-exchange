
import 'package:flutter/material.dart';
import '../l10n/app_locale.dart';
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
    'EUR': 'اليورو',
    'GBP': 'الجنيه الإسترليني',
    'TRY': 'الليرة التركية',
    'SAR': 'الريال السعودي',
    'AED': 'الدرهم الإماراتي',
    'JPY': 'الين الياباني',
    'CNY': 'اليوان الصيني',
    'KWD': 'الدينار الكويتي',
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
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error = tx(context, 'تعذر تحميل أسعار العملات. حاول مرة أخرى.');
        _loading = false;
      });
    }
  }

  String _formatRate(dynamic value) {
    if (value is! num) return 'غير متوفر';
    return value.toStringAsFixed(2);
  }

  Widget _dollarCard() {
    return Card(
      color: const Color(0xFF123D30),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'الدولار الأمريكي مقابل الدينار العراقي',
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      const Text(
                        'شراء الصيرفة',
                        style: TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${_formatRate(_rates['USD_BUY'])} د.ع',
                        style: const TextStyle(
                          color: Color(0xFFD6AD55),
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 1,
                  height: 48,
                  color: Colors.white24,
                ),
                Expanded(
                  child: Column(
                    children: [
                      const Text(
                        'بيع الصيرفة',
                        style: TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${_formatRate(_rates['USD_SELL'])} د.ع',
                        style: const TextStyle(
                          color: Color(0xFFD6AD55),
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _currencyCard(String code, String name) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF16865B).withValues(alpha: 0.12),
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
          name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('1 $code'),
        trailing: Text(
          '${_formatRate(_rates[code])} د.ع',
          style: const TextStyle(
            color: Color(0xFF123D30),
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tx(context, 'أسعار العملات')),
        actions: [
          IconButton(
            onPressed: _loading ? null : _loadRates,
            icon: const Icon(Icons.refresh),
            tooltip: tx(context, 'تحديث الأسعار'),
          ),
        ],
      ),
      body: Directionality(
        textDirection: ['ar', 'ku', 'fa'].contains(Localizations.localeOf(context).languageCode) ? TextDirection.rtl : TextDirection.ltr,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.cloud_off, size: 48),
                        const SizedBox(height: 12),
                        Text(_error!),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _loadRates,
                          child: Text(tx(context, 'إعادة المحاولة')),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadRates,
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        _dollarCard(),
                        const SizedBox(height: 18),
                        const Text(
                          tx(context, 'العملات العالمية مقابل الدينار العراقي'),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF123D30),
                          ),
                        ),
                        const SizedBox(height: 12),
                        ..._names.entries.map(
                          (entry) => _currencyCard(
                            entry.key,
                            entry.value,
                          ),
                        ),
                        if (_lastUpdate != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            'وقت جلب البيانات: '
                            '${_lastUpdate!.hour.toString().padLeft(2, '0')}:'
                            '${_lastUpdate!.minute.toString().padLeft(2, '0')}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
      ),
    );
  }
}
