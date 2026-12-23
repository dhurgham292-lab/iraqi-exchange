
import 'package:flutter/material.dart';
import '../l10n/app_locale.dart';
import 'package:flutter/services.dart';

class GoldCalculatorScreen extends StatefulWidget {
  const GoldCalculatorScreen({super.key});

  @override
  State<GoldCalculatorScreen> createState() =>
      _GoldCalculatorScreenState();
}

class _GoldCalculatorScreenState
    extends State<GoldCalculatorScreen> {
  final _priceController = TextEditingController();
  final _workmanshipController = TextEditingController();
  final _weightController = TextEditingController();

  String _karat = '21';
  double? _total;

  @override
  void dispose() {
    _priceController.dispose();
    _workmanshipController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  double? _readNumber(String value) {
    return double.tryParse(value.trim());
  }

  void _calculate() {
    final price = _readNumber(_priceController.text);
    final workmanship =
        _workmanshipController.text.trim().isEmpty
            ? 0.0
            : _readNumber(_workmanshipController.text);
    final weight = _readNumber(_weightController.text);

    if (price == null ||
        workmanship == null ||
        weight == null ||
        price <= 0 ||
        workmanship < 0 ||
        weight <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى إدخال قيم صحيحة'),
        ),
      );
      return;
    }

    setState(() {
      _total = weight * (price + workmanship);
    });
  }

  Widget _numberField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required String suffix,
  }) {
    return TextField(
      controller: controller,
      keyboardType:
          const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
      ],
      onChanged: (_) {
        if (_total != null) {
          setState(() => _total = null);
        }
      },
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        suffixText: suffix,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tx(context, 'حاسبة الذهب')),
      ),
      body: Directionality(
        textDirection: ['ar', 'ku', 'fa'].contains(Localizations.localeOf(context).languageCode) ? TextDirection.rtl : TextDirection.ltr,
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
                    'احسب قيمة الذهب',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'أدخل الأسعار التي تريد الحساب على أساسها',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              value: _karat,
              decoration: InputDecoration(
                labelText: 'عيار الذهب',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: const [
                DropdownMenuItem(value: '24', child: Text('عيار 24')),
                DropdownMenuItem(value: '22', child: Text('عيار 22')),
                DropdownMenuItem(value: '21', child: Text('عيار 21')),
                DropdownMenuItem(value: '18', child: Text('عيار 18')),
              ],
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  _karat = value;
                  _total = null;
                });
              },
            ),
            const SizedBox(height: 14),
            _numberField(
              controller: _priceController,
              label: 'سعر غرام عيار $_karat',
              hint: 'أدخل سعر الغرام الواحد',
              suffix: 'د.ع',
            ),
            const SizedBox(height: 14),
            _numberField(
              controller: _workmanshipController,
              label: 'أجرة الصياغة لكل غرام (اختياري)',
              hint: 'اتركه فارغاً إذا لم توجد أجرة',
              suffix: 'د.ع',
            ),
            const SizedBox(height: 14),
            _numberField(
              controller: _weightController,
              label: 'وزن الذهب بالغرام',
              hint: 'أدخل الوزن',
              suffix: 'غرام',
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _calculate,
                icon: const Icon(Icons.calculate_outlined),
                label: const Text(
                  'احسب القيمة',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF16865B),
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            if (_total != null) ...[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFE5F2E9),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF16865B),
                  ),
                ),
                child: Column(
                  children: [
                    const Text(
                      'القيمة الإجمالية',
                      style: TextStyle(
                        color: Color(0xFF123D30),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${_total!.toStringAsFixed(0)} د.ع',
                      style: const TextStyle(
                        color: Color(0xFF16865B),
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            const Text(
              'الحساب تقديري وفق سعر الغرام وأجرة الصياغة اللذين أدخلتهما. لا يحدد التطبيق أسعار البيع أو الشراء.',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
