
import 'package:flutter/material.dart';
import '../services/gold_service.dart';

class GoldScreen extends StatefulWidget {
  const GoldScreen({super.key});

  @override
  State<GoldScreen> createState() => _GoldScreenState();
}

class _GoldScreenState extends State<GoldScreen> {
  final GoldService _service = GoldService();

  Map<String, double> _prices = {};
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

  Widget _priceCard({
    required String title,
    required String keyName,
    required String description,
  }) {
    final price = _prices[keyName];

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 14),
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
          price == null
              ? 'غير متوفر'
              : '\$${price.toStringAsFixed(2)}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF16865B),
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
        title: const Text('أسعار الذهب'),
        actions: [
          IconButton(
            onPressed: _loading ? null : _loadPrices,
            icon: const Icon(Icons.refresh),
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
                          onPressed: _loadPrices,
                          child: const Text('إعادة المحاولة'),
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
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                'أسعار الذهب العالمية',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'السعر بالدولار الأمريكي لكل غرام',
                                style: TextStyle(
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        _priceCard(
                          title: 'ذهب عيار 24',
                          keyName: 'gold_usd_per_gram_24k',
                          description: 'غرام واحد - نقاء 999',
                        ),
                        _priceCard(
                          title: 'ذهب عيار 21',
                          keyName: 'gold_usd_per_gram_21k',
                          description: 'غرام واحد - نقاء 875',
                        ),
                        _priceCard(
                          title: 'ذهب عيار 18',
                          keyName: 'gold_usd_per_gram_18k',
                          description: 'غرام واحد - نقاء 750',
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'الأسعار المعروضة تقديرية عالمية، ولا تمثل سعر البيع أو الشراء لدى محلات الذهب العراقية.',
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
