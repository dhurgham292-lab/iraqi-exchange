
import 'package:flutter/material.dart';
import '../services/business_price_service.dart';

class BusinessPricesScreen extends StatefulWidget {
  final String businessId;

  const BusinessPricesScreen({
    super.key,
    required this.businessId,
  });

  @override
  State<BusinessPricesScreen> createState() =>
      _BusinessPricesScreenState();
}

class _BusinessPricesScreenState extends State<BusinessPricesScreen> {
  final BusinessPriceService _service = BusinessPriceService();

  static const Color darkGreen = Color(0xFF123D30);
  static const Color green = Color(0xFF16865B);
  static const Color gold = Color(0xFFD6AD55);

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();

  String _itemType = 'currency';
  String _currency = 'IQD';
  String _priceType = 'sell';

  bool _loading = true;
  bool _saving = false;

  List<dynamic> _prices = [];

  @override
  void initState() {
    super.initState();
    _loadPrices();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _loadPrices() async {
    try {
      final result =
          await _service.getMyPrices(widget.businessId);

      if (!mounted) return;

      setState(() {
        _prices = result;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => _loading = false);
      _message('تعذر تحميل الأسعار: $e');
    }
  }

  Future<void> _savePrice() async {
    if (!_formKey.currentState!.validate()) return;

    final price = double.tryParse(
      _priceController.text.trim().replaceAll(',', ''),
    );

    if (price == null || price <= 0) {
      _message('أدخل سعراً صحيحاً أكبر من صفر');
      return;
    }

    setState(() => _saving = true);

    try {
      await _service.updatePrice(
        businessId: widget.businessId,
        itemType: _itemType,
        itemName: _nameController.text.trim(),
        price: price,
        currency: _currency,
      );

      if (!mounted) return;

      _nameController.clear();
      _priceController.clear();

      _message('تم إرسال تحديث السعر');

      await _loadPrices();
    } catch (e) {
      _message('تعذر حفظ السعر: $e');
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value)),
    );
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textDirection: TextDirection.rtl,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'هذا الحقل مطلوب';
        }
        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF1F7F3),
        appBar: AppBar(
          title: const Text('إدارة أسعار المنشأة'),
          centerTitle: true,
          backgroundColor: darkGreen,
          foregroundColor: Colors.white,
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: darkGreen,
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.price_change, color: gold, size: 32),
                  SizedBox(height: 10),
                  Text(
                    'أسعار منشأتك',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 7),
                  Text(
                    'أدخل الأسعار التي تعتمدها منشأتك يدوياً. '
                    'لا يقوم التطبيق بإضافة هوامش أو تعديل الأسعار تلقائياً.',
                    style: TextStyle(
                      color: Colors.white70,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            Form(
              key: _formKey,
              child: Column(
                children: [
                  DropdownButtonFormField<String>(
                    value: _itemType,
                    decoration: const InputDecoration(
                      labelText: 'نوع السعر',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'currency',
                        child: Text('عملة'),
                      ),
                      DropdownMenuItem(
                        value: 'gold',
                        child: Text('ذهب'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _itemType = value);
                      }
                    },
                  ),

                  const SizedBox(height: 13),

                  _field(
                    label: 'اسم العملة أو العيار',
                    controller: _nameController,
                  ),

                  const SizedBox(height: 13),

                  DropdownButtonFormField<String>(
                    value: _priceType,
                    decoration: const InputDecoration(
                      labelText: 'نوع السعر',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'sell',
                        child: Text('سعر البيع'),
                      ),
                      DropdownMenuItem(
                        value: 'buy',
                        child: Text('سعر الشراء'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _priceType = value);
                      }
                    },
                  ),

                  const SizedBox(height: 13),

                  DropdownButtonFormField<String>(
                    value: _currency,
                    decoration: const InputDecoration(
                      labelText: 'العملة المستخدمة',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'IQD',
                        child: Text('دينار عراقي IQD'),
                      ),
                      DropdownMenuItem(
                        value: 'USD',
                        child: Text('دولار أمريكي USD'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _currency = value);
                      }
                    },
                  ),

                  const SizedBox(height: 13),

                  _field(
                    label: 'السعر',
                    controller: _priceController,
                    keyboardType:
                        const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),

                  const SizedBox(height: 18),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: _saving ? null : _savePrice,
                      icon: _saving
                          ? const SizedBox(
                              width: 19,
                              height: 19,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.save),
                      label: Text(
                        _saving ? 'جارٍ الحفظ...' : 'حفظ السعر',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            const Text(
              'الأسعار المسجلة',
              style: TextStyle(
                color: darkGreen,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            if (_loading)
              const Center(child: CircularProgressIndicator())
            else if (_prices.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('لا توجد أسعار مسجلة حالياً'),
                ),
              )
            else
              ..._prices.map((entry) {
                final item =
                    Map<String, dynamic>.from(entry as Map);

                final name = item['item_name']?.toString() ??
                    item['name']?.toString() ??
                    'غير محدد';

                final price = item['price']?.toString() ?? '—';
                final currency =
                    item['currency']?.toString() ?? 'IQD';

                final type =
                    item['price_type']?.toString() ?? '';

                return Card(
                  color: Colors.white,
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFE3F1E8),
                      child: Icon(
                        Icons.monetization_on,
                        color: green,
                      ),
                    ),
                    title: Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      type == 'buy' ? 'شراء' : 'بيع',
                    ),
                    trailing: Text(
                      '$price $currency',
                      style: const TextStyle(
                        color: darkGreen,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
