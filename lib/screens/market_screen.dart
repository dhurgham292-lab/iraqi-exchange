import 'dart:ui' as ui;
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  static const String apiUrl =
      'https://iraqi-exchange-api-test.dhurgham2014.workers.dev/market';

  static const String sourceUrl =
      'https://iqdrates.com/commodities?kind=city';

  static const Color darkGreen = Color(0xFF123D30);
  static const Color green = Color(0xFF16865B);
  static const Color gold = Color(0xFFD6AD55);

  bool isLoading = true;
  String? errorMessage;
  Map<String, dynamic>? marketData;

  @override
  void initState() {
    super.initState();
    fetchMarket();
  }

  Future<void> fetchMarket() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await http
          .get(Uri.parse(apiUrl))
          .timeout(const Duration(seconds: 20));

      if (response.statusCode != 200) {
        throw Exception('تعذر تحميل بيانات السوق');
      }

      final decoded = jsonDecode(response.body);

      if (decoded is! Map ||
          decoded['cities'] is! List) {
        throw Exception('بيانات السوق غير صالحة');
      }

      if (mounted) {
        setState(() {
          marketData = Map<String, dynamic>.from(decoded);
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = 'تعذر الاتصال بمصدر أسعار السوق';
          isLoading = false;
        });
      }
    }
  }

  String formatPrice(dynamic value) {
    if (value is! num) return 'غير متوفر';
    return NumberFormat('#,##0').format(value);
  }

  String formatDate(dynamic value) {
    if (value is! String || value.isEmpty) {
      return 'وقت التحديث غير متوفر';
    }

    try {
      final date = DateTime.parse(value).toLocal();
      return DateFormat('yyyy/MM/dd - HH:mm').format(date);
    } catch (_) {
      return 'وقت التحديث غير متوفر';
    }
  }

  Future<void> openSource() async {
    final uri = Uri.parse(sourceUrl);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final cities = marketData?['cities'] as List? ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('السوق المحلي العراقي'),
        actions: [
          IconButton(
            tooltip: 'تحديث الأسعار',
            onPressed: isLoading ? null : fetchMarket,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: RefreshIndicator(
          onRefresh: fetchMarket,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: darkGreen,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'أسعار السوق العراقي',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'أسعار بيع الدولار مقابل الدينار العراقي',
                      style: TextStyle(color: Colors.white70),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'السعر لكل 100 دولار أمريكي',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              if (isLoading)
                const Padding(
                  padding: EdgeInsets.all(35),
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                ),

              if (errorMessage != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.cloud_off,
                          size: 42,
                          color: Colors.redAccent,
                        ),
                        const SizedBox(height: 10),
                        Text(errorMessage!),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: fetchMarket,
                          icon: const Icon(Icons.refresh),
                          label: const Text('إعادة المحاولة'),
                        ),
                      ],
                    ),
                  ),
                ),

              if (!isLoading && errorMessage == null) ...[
                Text(
                  'أسعار المدن (${cities.length})',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: darkGreen,
                  ),
                ),
                const SizedBox(height: 12),

                ...cities.map((item) {
                  if (item is! Map) {
                    return const SizedBox.shrink();
                  }

                  final city =
                      Map<String, dynamic>.from(item);

                  final fresh = city['isFresh'] == true;
                  final name =
                      city['city']?.toString() ?? 'مدينة';
                  final price = city['price'];
                  final valueAt = city['valueAt'];

                  return Card(
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const CircleAvatar(
                                backgroundColor:
                                    Color(0xFFE8F3ED),
                                child: Icon(
                                  Icons.location_city,
                                  color: green,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              Icon(
                                fresh
                                    ? Icons.check_circle
                                    : Icons.warning_amber,
                                color: fresh
                                    ? green
                                    : Colors.orange,
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'سعر البيع',
                            style: TextStyle(
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            crossAxisAlignment:
                                CrossAxisAlignment.end,
                            children: [
                              Text(
                                formatPrice(price),
                                style: const TextStyle(
                                  fontSize: 25,
                                  fontWeight: FontWeight.bold,
                                  color: darkGreen,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Padding(
                                padding: EdgeInsets.only(bottom: 4),
                                child: Text(
                                  'دينار',
                                  style: TextStyle(
                                    color: Colors.black54,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Icon(
                                Icons.access_time,
                                size: 15,
                                color: Colors.black54,
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  'آخر تحديث: ${formatDate(valueAt)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.black54,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (!fresh) ...[
                            const SizedBox(height: 9),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(9),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF3DF),
                                borderRadius:
                                    BorderRadius.circular(8),
                              ),
                              child: Text(
                                city['warning']?.toString() ??
                                    'تنبيه: السعر قديم',
                                style: const TextStyle(
                                  color: Color(0xFF9A5B00),
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }),

                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: gold,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'مصدر الأسعار',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Text('IQ Xchange'),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: openSource,
                          child: const Text(
                            'زيارة مصدر البيانات',
                            style: TextStyle(
                              color: green,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'تحديث بيانات المصدر: ${formatDate(marketData?['updatedAt'])}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'الأسعار إرشادية، وقد تختلف عن أسعار الصيرفات الفعلية. الأسعار القديمة موضحة بتنبيه.',
                          style: TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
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
