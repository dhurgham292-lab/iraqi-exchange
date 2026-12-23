
import 'package:flutter/material.dart';
import '../l10n/app_locale.dart';
import '../services/business_service.dart';

class ShopDirectoryScreen extends StatefulWidget {
  const ShopDirectoryScreen({super.key});

  @override
  State<ShopDirectoryScreen> createState() => _ShopDirectoryScreenState();
}

class _ShopDirectoryScreenState extends State<ShopDirectoryScreen> {
  static const Color darkGreen = Color(0xFF123D30);
  static const Color green = Color(0xFF16865B);
  static const Color gold = Color(0xFFD6AD55);

  final List<String> governorates = const [
    'جميع المحافظات',
    'بغداد',
    'البصرة',
    'نينوى',
    'أربيل',
    'النجف',
    'كربلاء',
    'بابل',
    'الأنبار',
    'ديالى',
    'كركوك',
    'ذي قار',
    'واسط',
    'ميسان',
    'المثنى',
    'القادسية',
    'صلاح الدين',
    'دهوك',
    'السليمانية',
  ];

  String selectedGovernorate = 'جميع المحافظات';
  int selectedType = 0;

  bool loading = false;
  String? error;
  List<Map<String, dynamic>> businesses = [];

  @override
  void initState() {
    super.initState();
    loadBusinesses();
  }

  String get businessType {
    switch (selectedType) {
      case 1:
        return 'gold';
      case 2:
        return 'payroll';
      default:
        return 'exchange';
    }
  }

  Future<void> loadBusinesses() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final result = await BusinessService.getBusinesses(
        type: businessType,
        governorate: selectedGovernorate == 'جميع المحافظات'
            ? null
            : selectedGovernorate,
      );

      result.sort((a, b) {
        final ratingComparison = _rating(b).compareTo(_rating(a));

        if (ratingComparison != 0) {
          return ratingComparison;
        }

        final aPlan = _planOrder(a);
        final bPlan = _planOrder(b);

        if (aPlan != bPlan) {
          return aPlan.compareTo(bPlan);
        }

        return _name(a).compareTo(_name(b));
      });

      if (!mounted) return;

      setState(() {
        businesses = result;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
        error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  int _planOrder(Map<String, dynamic> item) {
    final plan = (item['subscription_plan'] ??
            item['plan'] ??
            item['subscription'] ??
            '')
        .toString()
        .toLowerCase();

    if (plan.contains('premium') || plan.contains('مميز')) {
      return 0;
    }

    if (plan.contains('basic') || plan.contains('عادي')) {
      return 1;
    }

    return 2;
  }

  double _rating(Map<String, dynamic> item) {
    final value = item['rating'] ?? item['average_rating'] ?? 0;
    return double.tryParse(value.toString()) ?? 0;
  }

  String _name(Map<String, dynamic> item) {
    return (item['name'] ??
            item['business_name'] ??
            item['shop_name'] ??
            'منشأة')
        .toString();
  }

  String _phone(Map<String, dynamic> item) {
    return (item['phone'] ?? item['phone_number'] ?? '').toString();
  }

  String _whatsapp(Map<String, dynamic> item) {
    return (item['whatsapp'] ?? item['whatsapp_number'] ?? '').toString();
  }

  String _address(Map<String, dynamic> item) {
    return (item['address'] ?? item['location'] ?? '').toString();
  }

  Color _badgeColor(Map<String, dynamic> item) {
    switch (_planOrder(item)) {
      case 0:
        return green;
      case 1:
        return const Color(0xFF8052A5);
      default:
        return const Color(0xFF2879B9);
    }
  }

  String _badgeText(Map<String, dynamic> item) {
    switch (_planOrder(item)) {
      case 0:
        return 'مميز';
      case 1:
        return 'اشتراك عادي';
      default:
        return 'مسجل';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: ['ar', 'ku', 'fa'].contains(Localizations.localeOf(context).languageCode) ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
      backgroundColor: const Color(0xFFF1F7F3),
      appBar: AppBar(
        backgroundColor: darkGreen,
        foregroundColor: Colors.white,
        title: Text(tx(context, 'دليل المنشآت')),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Container(
            color: darkGreen,
            padding: const EdgeInsets.fromLTRB(10, 4, 10, 18),
            child: Row(
              children: [
                _typeButton('الصيرفات', 0),
                const SizedBox(width: 6),
                _typeButton('الصاغة', 1),
                const SizedBox(width: 6),
                _typeButton('منافذ توزيع الرواتب', 2),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: DropdownButtonFormField<String>(
              value: selectedGovernorate,
              decoration: InputDecoration(
                labelText: 'المحافظة',
                prefixIcon: const Icon(
                  Icons.location_on_outlined,
                  color: green,
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: governorates.map((governorate) {
                return DropdownMenuItem(
                  value: governorate,
                  child: Text(governorate),
                );
              }).toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  selectedGovernorate = value;
                });
                loadBusinesses();
              },
            ),
          ),
          Expanded(
            child: _buildContent(),
          ),
        ],
      ),
      ),
    );
  }

  Widget _typeButton(String title, int type) {
    final selected = selectedType == type;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          if (selectedType == type) return;
          setState(() {
            selectedType = type;
          });
          loadBusinesses();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 2),
          decoration: BoxDecoration(
            color: selected ? gold : Colors.white12,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? gold : Colors.white30,
            ),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: TextStyle(
              color: selected ? darkGreen : Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(color: green),
      );
    }

    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off,
                size: 48,
                color: Colors.grey,
              ),
              const SizedBox(height: 12),
              Text(error!, textAlign: TextAlign.center),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: loadBusinesses,
                child: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
      );
    }

    if (businesses.isEmpty) {
      return const Center(
        child: Text(
          'لا توجد منشآت متاحة حالياً',
          style: TextStyle(
            color: Colors.black54,
            fontSize: 16,
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: green,
      onRefresh: loadBusinesses,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
        itemCount: businesses.length,
        itemBuilder: (context, index) {
          return _businessCard(businesses[index]);
        },
      ),
    );
  }

  Widget _businessCard(Map<String, dynamic> item) {
    final phone = _phone(item);
    final whatsapp = _whatsapp(item);
    final address = _address(item);
    final rating = _rating(item);

    return Card(
      color: Colors.white,
      elevation: 1,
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
                const CircleAvatar(
                  backgroundColor: Color(0xFFE5F1EA),
                  child: Icon(
                    Icons.storefront,
                    color: darkGreen,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _name(item),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: darkGreen,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: _badgeColor(item).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _badgeText(item),
                    style: TextStyle(
                      color: _badgeColor(item),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            if (address.isNotEmpty) ...[
              const SizedBox(height: 12),
              _infoRow(Icons.location_on_outlined, address),
            ],
            const SizedBox(height: 8),
            _infoRow(
              Icons.star,
              rating > 0
                  ? '${rating.toStringAsFixed(1)} / 5'
                  : 'لا توجد تقييمات بعد',
              color: gold,
            ),
            if (phone.isNotEmpty) ...[
              const SizedBox(height: 8),
              _infoRow(Icons.phone_outlined, phone),
            ],
            if (whatsapp.isNotEmpty) ...[
              const SizedBox(height: 8),
              _infoRow(Icons.chat_outlined, 'WhatsApp: $whatsapp'),
            ],
          ],
        ),
      ),
    );
  }

  Widget _infoRow(
    IconData icon,
    String text, {
    Color color = Colors.black54,
  }) {
    return Row(
      children: [
        Icon(icon, size: 17, color: color),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}
