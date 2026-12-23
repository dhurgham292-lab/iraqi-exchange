
import 'package:flutter/material.dart';
import '../l10n/app_locale.dart';
import '../services/gold_service.dart';

class GoldScreen extends StatefulWidget {
  const GoldScreen({super.key});

  @override
  State<GoldScreen> createState() => _GoldScreenState();
}

class _GoldScreenState extends State<GoldScreen> {
  final GoldService _service = GoldService();

  Map<String, dynamic> _prices = {};
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPrices();
  }

  Future<void> _loadPrices() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await _service.fetchGoldPrices();

      if (!mounted) return;

      setState(() {
        _prices = result;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error = 'تعذر تحميل أسعار الذهب حالياً';
        _loading = false;
      });
    }
  }

  Widget _priceCard(String title, String keyName, String description) {
    final price = _prices[keyName];

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFFFF2D2),
          child: Icon(
            Icons.workspace_premium,
            color: Color(0xFFD6AD55),
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF123D30),
          ),
        ),
        subtitle: Text(description),
        trailing: Text(
          price is num
              ? '${price.toStringAsFixed(0)} د.ع'
              : 'غير متوفر',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF16865B),
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tx(context, 'أسعار الذهب في العراق')),
        actions: [
          IconButton(
            onPressed: _loading ? null : _loadPrices,
            icon: const Icon(Icons.refresh),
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
                          onPressed: _loadPrices,
                          child: Text(tx(context, 'إعادة المحاولة')),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadPrices,
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color(0xFF123D30),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'أسعار الذهب بالدينار العراقي',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'أسعار الغرام والمثقال حسب بيانات السوق المتاحة',
                                style: TextStyle(color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        _priceCard(
                          'ذهب عيار 24',
                          'xau_iqd_g24',
                          'سعر الغرام الواحد',
                        ),
                        _priceCard(
                          'ذهب عيار 21',
                          'xau_iqd_g21',
                          'سعر الغرام الواحد',
                        ),
                        _priceCard(
                          'مثقال ذهب عيار 24',
                          'xau_iqd_mithqal24',
                          'المثقال = 5 غرامات',
                        ),
                        _priceCard(
                          'مثقال ذهب عيار 21',
                          'xau_iqd_mithqal21',
                          'المثقال = 5 غرامات',
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'الأسعار استرشادية للسوق العراقي، ولا تمثل تسعيرة مؤكدة لدى محلات الذهب. قد تختلف أسعار البيع والشراء والمصنعية من محل إلى آخر.',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }
}
