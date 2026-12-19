
import 'package:flutter/material.dart';
import '../services/subscription_service.dart';

class SubscriptionScreen extends StatefulWidget {
  final String businessId;

  const SubscriptionScreen({
    super.key,
    required this.businessId,
  });

  @override
  State<SubscriptionScreen> createState() =>
      _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  final SubscriptionService _service = SubscriptionService();

  Map<String, dynamic>? _subscription;
  bool _loading = true;
  bool _sending = false;
  String _selectedPlan = 'basic';
  String _selectedPeriod = 'monthly';

  static const Color darkGreen = Color(0xFF123D30);
  static const Color green = Color(0xFF16865B);
  static const Color gold = Color(0xFFD6AD55);

  @override
  void initState() {
    super.initState();
    _loadSubscription();
  }

  Future<void> _loadSubscription() async {
    setState(() => _loading = true);

    try {
      final result =
          await _service.getSubscription(widget.businessId);

      if (!mounted) return;

      setState(() {
        _subscription = result;
      });
    } catch (e) {
      if (!mounted) return;
      _message('تعذر تحميل بيانات الاشتراك');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _startTrial() async {
    setState(() => _sending = true);

    try {
      await _service.startTrial(widget.businessId);

      if (!mounted) return;

      _message('تم إرسال طلب بدء التجربة');
      await _loadSubscription();
    } catch (e) {
      if (!mounted) return;
      _message(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }

  Future<void> _requestSubscription() async {
    setState(() => _sending = true);

    try {
      await _service.requestSubscription(
        businessId: widget.businessId,
        plan: _selectedPlan,
        period: _selectedPeriod,
      );

      if (!mounted) return;

      _message('تم إرسال طلب الاشتراك بنجاح');
      await _loadSubscription();
    } catch (e) {
      if (!mounted) return;
      _message(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value)),
    );
  }

  Widget _planCard({
    required String id,
    required String name,
    required String monthlyPrice,
    required String yearlyPrice,
    required Color color,
    required List<String> features,
  }) {
    final selected = _selectedPlan == id;

    return GestureDetector(
      onTap: () => setState(() => _selectedPlan = id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.08) : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: selected ? color : Colors.grey.shade300,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: TextStyle(
                      color: color,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (selected)
                  Icon(Icons.check_circle, color: color),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'شهرياً: $monthlyPrice دولار',
              style: const TextStyle(fontSize: 15),
            ),
            Text(
              'سنوياً: $yearlyPrice دولار',
              style: const TextStyle(fontSize: 15),
            ),
            const Divider(height: 22),
            ...features.map(
              (feature) => Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Row(
                  children: [
                    Icon(Icons.check, color: color, size: 18),
                    const SizedBox(width: 8),
                    Expanded(child: Text(feature)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الاشتراك والباقات'),
        backgroundColor: darkGreen,
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadSubscription,
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: darkGreen,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'حالة الاشتراك الحالي',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _subscription?['status']?.toString() ??
                              'لا يوجد اشتراك نشط',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (_subscription?['expires_at'] != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            'تاريخ الانتهاء: '
                            '${_subscription!['expires_at']}',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  const Text(
                    'التجربة المجانية',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: darkGreen,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('جرّب خدمات التطبيق لمدة 10 أيام مجاناً.'),
                  const SizedBox(height: 10),

                  OutlinedButton.icon(
                    onPressed: _sending ? null : _startTrial,
                    icon: const Icon(Icons.card_giftcard),
                    label: const Text('طلب التجربة المجانية'),
                  ),

                  const SizedBox(height: 22),

                  const Text(
                    'اختر الباقة المناسبة',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: darkGreen,
                    ),
                  ),
                  const SizedBox(height: 12),

                  _planCard(
                    id: 'basic',
                    name: 'الباقة العادية',
                    monthlyPrice: '7',
                    yearlyPrice: '60',
                    color: Colors.deepPurple,
                    features: const [
                      'صفحة مستقلة للمنشأة',
                      'إضافة وتحديث الأسعار يدوياً',
                      'الظهور في دليل الأعمال',
                    ],
                  ),

                  _planCard(
                    id: 'premium',
                    name: 'الباقة المميزة',
                    monthlyPrice: '15',
                    yearlyPrice: '130',
                    color: green,
                    features: const [
                      'أولوية الظهور في الدليل',
                      'شارة المنشأة المميزة',
                      'إحصاءات أوسع',
                      'إدارة العروض',
                    ],
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'مدة الاشتراك',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),

                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                        value: 'monthly',
                        label: Text('شهري'),
                      ),
                      ButtonSegment(
                        value: 'yearly',
                        label: Text('سنوي'),
                      ),
                    ],
                    selected: {_selectedPeriod},
                    onSelectionChanged: (value) {
                      setState(() => _selectedPeriod = value.first);
                    },
                  ),

                  const SizedBox(height: 15),

                  Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: gold.withOpacity(0.13),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'عرض خاص: ادفع قيمة شهرين واحصل على الشهر الثالث مجاناً.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),

                  const SizedBox(height: 20),

                  ElevatedButton(
                    onPressed:
                        _sending ? null : _requestSubscription,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: darkGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: _sending
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                        : const Text(
                            'طلب الاشتراك',
                            style: TextStyle(fontSize: 16),
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}
