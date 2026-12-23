
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../l10n/app_locale.dart';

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
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await http
          .get(
            Uri.parse(apiUrl),
            headers: {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode != 200) {
        throw Exception('Market request failed');
      }

      final decoded = jsonDecode(response.body);

      if (decoded is! Map || decoded['cities'] is! List) {
        throw Exception('Invalid market data');
      }

      if (!mounted) return;

      setState(() {
        marketData = Map<String, dynamic>.from(decoded);
        isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        errorMessage = tx(context, 'تعذر الاتصال بمصدر أسعار السوق. تحقق من الإنترنت وحاول مجدداً.');
        isLoading = false;
      });
    }
  }

  String formatPrice(BuildContext context, dynamic value) {
    if (value is! num) return tx(context, 'غير متوفر');
    return NumberFormat('#,##0', 'en').format(value);
  }

  String formatDate(BuildContext context, dynamic value) {
    if (value is! String || value.isEmpty) {
      return tx(context, 'وقت التحديث غير متوفر');
    }

    try {
      final date = DateTime.parse(value).toLocal();
      return DateFormat('yyyy/MM/dd - HH:mm', 'en').format(date);
    } catch (_) {
      return 'وقت التحديث غير متوفر';
    }
  }

  Future<void> openSource() async {
    try {
      await launchUrl(
        Uri.parse(sourceUrl),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tx(context, 'تعذر فتح رابط المصدر')),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cities = marketData?['cities'] as List? ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Text(tx(context, 'السوق المحلي العراقي')),
        actions: [
          IconButton(
            tooltip: tx(context, 'تحديث الأسعار'),
            onPressed: isLoading ? null : fetchMarket,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Directionality(
        textDirection: ['ar', 'ku', 'fa'].contains(Localizations.localeOf(context).languageCode) ? ui.TextDirection.rtl : ui.TextDirection.ltr,
        child: RefreshIndicator(
          onRefresh: fetchMarket,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(12),
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: darkGreen,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tx(context, 'أسعار السوق العراقي'),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      tx(context, 'متابعة أسعار بيع الدولار في المدن العراقية'),
                      style: TextStyle(color: Colors.white70),
                    ),
                    SizedBox(height: 8),
                    Text(
                      tx(context, 'السعر لكل 100 دولار أمريكي'),
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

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
                        const SizedBox(height: 12),
                        Text(
                          errorMessage!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: fetchMarket,
                          icon: const Icon(Icons.refresh),
                          label: Text(tx(context, 'إعادة المحاولة')),
                        ),
                      ],
                    ),
                  ),
                ),

              if (!isLoading && errorMessage == null) ...[
                Text(
                  '${tx(context, 'أسعار المدن')} (${cities.length})',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: darkGreen,
                  ),
                ),
                const SizedBox(height: 12),

                if (cities.isEmpty)
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(18),
                      child: Text(
                        tx(context, 'لا توجد أسعار متاحة حالياً.'),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),

                ...cities.map((item) {
                  if (item is! Map) {
                    return const SizedBox.shrink();
                  }

                  final city = Map<String, dynamic>.from(item);
                  final fresh = city['isFresh'] == true;
                  final name = city['city']?.toString() ?? 'مدينة';
                  final price = city['price'];
                  final valueAt = city['valueAt'];

                  return Card(
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const CircleAvatar(
                                radius: 14,
                                backgroundColor: Color(0xFFE8F3ED),
                                child: Icon(
                                  Icons.location_city,
                                  color: green,
                                ),
                              ),
                              const SizedBox(width: 8),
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
                                color: fresh ? green : Colors.orange,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            tx(context, 'سعر البيع لكل 100 دولار'),
                            style: TextStyle(
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                formatPrice(context, price),
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: darkGreen,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Padding(
                                padding: EdgeInsets.only(bottom: 4),
                                child: Text(
                                  'د.ع',
                                  style: TextStyle(
                                    color: Colors.black54,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 7),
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
                                  '${tx(context, 'آخر تحديث: ')}${formatDate(context, valueAt)}',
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
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                city['warning']?.toString() ??
                                    tx(context, 'السعر قديم أو وقت تحديثه غير متوفر'),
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.info_outline, color: gold),
                            SizedBox(width: 8),
                            Text(
                              tx(context, 'مصدر الأسعار'),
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
                          child: Text(
                            tx(context, 'زيارة مصدر البيانات'),
                            style: TextStyle(
                              color: green,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${tx(context, 'تحديث بيانات المصدر: ')}${formatDate(context, marketData?['updatedAt'])}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          tx(context, 'الأسعار إرشادية وقد تختلف عن أسعار الصيرفات الفعلية. الأسعار القديمة موضحة بتنبيه.'),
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
