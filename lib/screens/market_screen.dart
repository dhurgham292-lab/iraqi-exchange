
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

  dynamic _latestUpdateValue(List<dynamic> cities) {
    final updatedAt = marketData?['updatedAt'];
    if (updatedAt is String && updatedAt.isNotEmpty) return updatedAt;

    DateTime? latest;
    for (final item in cities) {
      if (item is! Map) continue;
      final value = item['valueAt'];
      if (value is! String || value.isEmpty) continue;
      final parsed = DateTime.tryParse(value);
      if (parsed != null && (latest == null || parsed.isAfter(latest))) {
        latest = parsed;
      }
    }
    return latest?.toIso8601String();
  }

  String _localizedProvinceName(BuildContext context, String rawName) {
    final language = Localizations.localeOf(context).languageCode;
    final normalized = rawName
        .trim()
        .toLowerCase()
        .replaceAll('_', ' ')
        .replaceAll('-', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(' governorate', '')
        .replaceAll(' province', '');

    const aliases = <String, String>{
      'al anbar': 'anbar',
      'anbar': 'anbar',
      'baghdad': 'baghdad',
      'basra': 'basra',
      'basrah': 'basra',
      'duhok': 'duhok',
      'dohuk': 'duhok',
      'erbil': 'erbil',
      'arbil': 'erbil',
      'arbīl': 'erbil',
      'babylon': 'babil',
      'babil': 'babil',
      'hillah': 'babil',
      'diyala': 'diyala',
      'baqubah': 'diyala',
      'karbala': 'karbala',
      'kerbala': 'karbala',
      'kirkuk': 'kirkuk',
      'maysan': 'maysan',
      'am tres': 'maysan',
      'muthanna': 'muthanna',
      'samawah': 'muthanna',
      'najaf': 'najaf',
      'al najaf': 'najaf',
      'nineveh': 'nineveh',
      'ninawa': 'nineveh',
      'mosul': 'nineveh',
      'qadisiyah': 'qadisiyah',
      'al qadisiyah': 'qadisiyah',
      'diwaniyah': 'qadisiyah',
      'salah al din': 'salah al din',
      'saladin': 'salah al din',
      'tikrit': 'salah al din',
      'sulaymaniyah': 'sulaymaniyah',
      'sulaimani': 'sulaymaniyah',
      'sulaimaniya': 'sulaymaniyah',
      'wasit': 'wasit',
      'kut': 'wasit',
      'thi qar': 'thi qar',
      'dhi qar': 'thi qar',
      'nasiriyah': 'thi qar',
      'halabja': 'halabja',
      'الأنبار': 'anbar',
      'بغداد': 'baghdad',
      'البصرة': 'basra',
      'دهوك': 'duhok',
      'أربيل': 'erbil',
      'اربيل': 'erbil',
      'بابل': 'babil',
      'ديالى': 'diyala',
      'كربلاء': 'karbala',
      'كركوك': 'kirkuk',
      'ميسان': 'maysan',
      'المثنى': 'muthanna',
      'النجف': 'najaf',
      'نينوى': 'nineveh',
      'القادسية': 'qadisiyah',
      'صلاح الدين': 'salah al din',
      'السليمانية': 'sulaymaniyah',
      'واسط': 'wasit',
      'ذي قار': 'thi qar',
      'حلبجة': 'halabja',
    };

    final key = aliases[normalized] ?? normalized;
    const names = <String, Map<String, String>>{
      'ar': {
        'anbar': 'الأنبار', 'baghdad': 'بغداد', 'basra': 'البصرة',
        'duhok': 'دهوك', 'erbil': 'أربيل', 'babil': 'بابل',
        'diyala': 'ديالى', 'karbala': 'كربلاء', 'kirkuk': 'كركوك',
        'maysan': 'ميسان', 'muthanna': 'المثنى', 'najaf': 'النجف',
        'nineveh': 'نينوى', 'qadisiyah': 'القادسية',
        'salah al din': 'صلاح الدين', 'sulaymaniyah': 'السليمانية',
        'wasit': 'واسط', 'thi qar': 'ذي قار', 'halabja': 'حلبجة',
      },
      'en': {
        'anbar': 'Anbar', 'baghdad': 'Baghdad', 'basra': 'Basra',
        'duhok': 'Duhok', 'erbil': 'Erbil', 'babil': 'Babil',
        'diyala': 'Diyala', 'karbala': 'Karbala', 'kirkuk': 'Kirkuk',
        'maysan': 'Maysan', 'muthanna': 'Muthanna', 'najaf': 'Najaf',
        'nineveh': 'Nineveh', 'qadisiyah': 'Al-Qadisiyah',
        'salah al din': 'Saladin', 'sulaymaniyah': 'Sulaymaniyah',
        'wasit': 'Wasit', 'thi qar': 'Dhi Qar', 'halabja': 'Halabja',
      },
      'ku': {
        'anbar': 'ئەنبار', 'baghdad': 'بەغدا', 'basra': 'بەسرە',
        'duhok': 'دهۆک', 'erbil': 'هەولێر', 'babil': 'بابل',
        'diyala': 'دیالە', 'karbala': 'کەربەلا', 'kirkuk': 'کەرکووک',
        'maysan': 'مەیسان', 'muthanna': 'موسەننا', 'najaf': 'نەجەف',
        'nineveh': 'نەینەوا', 'qadisiyah': 'قادسییە',
        'salah al din': 'سەلاحەدین', 'sulaymaniyah': 'سلێمانی',
        'wasit': 'واسط', 'thi qar': 'زی قار', 'halabja': 'هەڵەبجە',
      },
      'fa': {
        'anbar': 'انبار', 'baghdad': 'بغداد', 'basra': 'بصره',
        'duhok': 'دهوک', 'erbil': 'اربیل', 'babil': 'بابل',
        'diyala': 'دیاله', 'karbala': 'کربلا', 'kirkuk': 'کرکوک',
        'maysan': 'میسان', 'muthanna': 'مثنی', 'najaf': 'نجف',
        'nineveh': 'نینوا', 'qadisiyah': 'قادسیه',
        'salah al din': 'صلاح‌الدین', 'sulaymaniyah': 'سلیمانیه',
        'wasit': 'واسط', 'thi qar': 'ذی‌قار', 'halabja': 'حلبچه',
      },
    };

    return names[language]?[key] ?? names['ar']?[key] ?? rawName;
  }

  @override
  Widget build(BuildContext context) {
    final cities = marketData?['cities'] as List? ?? [];
    final latestUpdate = _latestUpdateValue(cities);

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
        textDirection: ['ar', 'ku', 'fa'].contains(Localizations.localeOf(context).languageCode)
            ? ui.TextDirection.rtl
            : ui.TextDirection.ltr,
        child: RefreshIndicator(
          onRefresh: fetchMarket,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            children: [
              if (latestUpdate != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F3ED),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.access_time, size: 17, color: darkGreen),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          '${tx(context, 'آخر تحديث: ')}${formatDate(context, latestUpdate)}',
                          style: const TextStyle(
                            color: darkGreen,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (isLoading)
                const Padding(
                  padding: EdgeInsets.all(35),
                  child: Center(child: CircularProgressIndicator()),
                ),
              if (errorMessage != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        const Icon(Icons.cloud_off, size: 42, color: Colors.redAccent),
                        const SizedBox(height: 12),
                        Text(errorMessage!, textAlign: TextAlign.center),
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
                if (cities.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Text(
                        tx(context, 'لا توجد أسعار متاحة حالياً.'),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ...cities.map((item) {
                  if (item is! Map) return const SizedBox.shrink();

                  final city = Map<String, dynamic>.from(item);
                  final rawName = city['city']?.toString() ?? '';
                  final name = _localizedProvinceName(context, rawName);
                  final price = city['price'];

                  return Card(
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 6),
                    elevation: 0.5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              color: darkGreen,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${formatPrice(context, price)} د.ع',
                            style: const TextStyle(
                              color: darkGreen,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
