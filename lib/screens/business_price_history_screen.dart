
import 'package:flutter/material.dart';
import '../services/business_price_history_service.dart';

class BusinessPriceHistoryScreen extends StatefulWidget {
  final String businessId;

  const BusinessPriceHistoryScreen({
    super.key,
    required this.businessId,
  });

  @override
  State<BusinessPriceHistoryScreen> createState() =>
      _BusinessPriceHistoryScreenState();
}

class _BusinessPriceHistoryScreenState
    extends State<BusinessPriceHistoryScreen> {
  final BusinessPriceHistoryService _service =
      BusinessPriceHistoryService();

  static const Color darkGreen = Color(0xFF123D30);
  static const Color green = Color(0xFF16865B);
  static const Color gold = Color(0xFFD6AD55);

  bool _loading = true;
  String? _error;
  List<dynamic> _history = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await _service.getHistory(
        widget.businessId,
        limit: 100,
      );

      if (!mounted) return;

      setState(() {
        _history = result;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  String _formatDate(dynamic value) {
    if (value == null) return 'الوقت غير متوفر';

    try {
      final date = DateTime.parse(value.toString()).toLocal();

      final day = date.day.toString().padLeft(2, '0');
      final month = date.month.toString().padLeft(2, '0');
      final year = date.year;

      final hour = date.hour.toString().padLeft(2, '0');
      final minute = date.minute.toString().padLeft(2, '0');

      return '$year/$month/$day - $hour:$minute';
    } catch (_) {
      return value.toString();
    }
  }

  String _value(Map<String, dynamic> item, List<String> keys) {
    for (final key in keys) {
      final value = item[key];
      if (value != null) return value.toString();
    }
    return '—';
  }

  Widget _historyCard(dynamic entry) {
    final item = Map<String, dynamic>.from(entry as Map);

    final name = _value(
      item,
      ['item_name', 'name'],
    );

    final oldPrice = _value(
      item,
      ['old_price', 'previous_price'],
    );

    final newPrice = _value(
      item,
      ['new_price', 'price'],
    );

    final currency = _value(
      item,
      ['currency'],
    );

    final date = _formatDate(
      item['created_at'] ??
          item['updated_at'] ??
          item['createdAt'],
    );

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.history,
                  color: green,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(
                      color: darkGreen,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: _priceColumn(
                    'السعر السابق',
                    oldPrice,
                    currency,
                    Colors.grey.shade700,
                  ),
                ),
                const Icon(
                  Icons.arrow_back,
                  color: gold,
                ),
                Expanded(
                  child: _priceColumn(
                    'السعر الجديد',
                    newPrice,
                    currency,
                    green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(
                  Icons.access_time,
                  size: 16,
                  color: Colors.grey,
                ),
                const SizedBox(width: 6),
                Text(
                  date,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _priceColumn(
    String title,
    String price,
    String currency,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          '$price $currency',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF1F7F3),
        appBar: AppBar(
          title: const Text('سجل تغيّر الأسعار'),
          centerTitle: true,
          backgroundColor: darkGreen,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              onPressed: _loadHistory,
              icon: const Icon(Icons.refresh),
              tooltip: 'تحديث السجل',
            ),
          ],
        ),
        body: _loading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 42,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'تعذر تحميل سجل الأسعار\n$_error',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 14),
                          ElevatedButton(
                            onPressed: _loadHistory,
                            child: const Text('إعادة المحاولة'),
                          ),
                        ],
                      ),
                    ),
                  )
                : _history.isEmpty
                    ? const Center(
                        child: Text(
                          'لا توجد تغييرات مسجلة حتى الآن',
                          style: TextStyle(
                            color: darkGreen,
                            fontSize: 15,
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadHistory,
                        child: ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: darkGreen,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.receipt_long,
                                    color: gold,
                                    size: 30,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'سجل التعديلات',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 17,
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          'عدد التغييرات: ${_history.length}',
                                          style: const TextStyle(
                                            color: Colors.white70,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 18),
                            ..._history.map(_historyCard),
                          ],
                        ),
                      ),
      ),
    );
  }
}
