
import 'package:flutter/material.dart';
import '../services/business_account_service.dart';

class BusinessApplicationScreen extends StatefulWidget {
  const BusinessApplicationScreen({super.key});

  @override
  State<BusinessApplicationScreen> createState() =>
      _BusinessApplicationScreenState();
}

class _BusinessApplicationScreenState
    extends State<BusinessApplicationScreen> {
  final _formKey = GlobalKey<FormState>();

  final _businessNameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _whatsappController = TextEditingController();

  final BusinessAccountService _service = BusinessAccountService();

  static const Color darkGreen = Color(0xFF123D30);
  static const Color green = Color(0xFF16865B);
  static const Color gold = Color(0xFFD6AD55);

  final List<String> _governorates = const [
    'بغداد',
    'البصرة',
    'نينوى',
    'أربيل',
    'النجف',
    'كربلاء',
    'بابل',
    'كركوك',
    'ديالى',
    'الأنبار',
    'ذي قار',
    'ميسان',
    'واسط',
    'القادسية',
    'المثنى',
    'صلاح الدين',
    'دهوك',
    'السليمانية',
    'حلبجة',
  ];

  String _businessType = 'exchange';
  String? _governorate;
  bool _isSubmitting = false;

  bool get _isPayroll => _businessType == 'payroll';

  @override
  void dispose() {
    _businessNameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _whatsappController.dispose();
    super.dispose();
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'هذا الحقل مطلوب';
    }
    return null;
  }

  Future<void> _submitApplication() async {
    if (!_formKey.currentState!.validate()) return;

    if (_governorate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى اختيار المحافظة')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      await _service.submitApplication(
        businessName: _businessNameController.text.trim(),
        businessType: _businessType,
        governorate: _governorate!,
        address: _addressController.text.trim(),
        phone: _phoneController.text.trim(),
        whatsapp: _whatsappController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم إرسال طلب المنشأة للمراجعة الإدارية'),
          backgroundColor: green,
        ),
      );

      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تعذر إرسال الطلب: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  InputDecoration _decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: green),
      filled: true,
      fillColor: const Color(0xFFF1F7F3),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFDCE8DF)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: green, width: 1.5),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textDirection: TextDirection.rtl,
      decoration: _decoration(label, icon),
      validator: validator ?? _requiredValidator,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF1F7F3),
        appBar: AppBar(
          title: const Text(
            'تسجيل منشأة جديدة',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: darkGreen,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: darkGreen,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.storefront, color: gold, size: 34),
                      SizedBox(height: 10),
                      Text(
                        'انضم إلى دليل البورصة العراقية',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 7),
                      Text(
                        'أدخل بيانات منشأتك لإرسال طلب التسجيل والمراجعة الإدارية.',
                        style: TextStyle(
                          color: Colors.white70,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                const Text(
                  'نوع المنشأة',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: darkGreen,
                  ),
                ),
                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(
                      child: _typeCard(
                        title: 'صيرفة',
                        icon: Icons.currency_exchange,
                        value: 'exchange',
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: _typeCard(
                        title: 'محل ذهب',
                        icon: Icons.diamond_outlined,
                        value: 'gold',
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: _typeCard(
                        title: 'منفذ توزيع رواتب',
                        icon: Icons.account_balance_wallet_outlined,
                        value: 'payroll',
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                if (_isPayroll)
                  _notice(
                    icon: Icons.info_outline,
                    message:
                        'منافذ توزيع الرواتب لا تحتاج حالياً إلى رفع إجازات أو وثائق رسمية. '
                        'سيتم مراجعة الطلب من الإدارة والموافقة عليه قبل ظهوره في الدليل.',
                  )
                else
                  _notice(
                    icon: Icons.verified_user_outlined,
                    message:
                        'تخضع طلبات الصيرفات ومحلات الذهب لمراجعة الإدارة والتحقق من الوثائق المطلوبة قبل اعتماد المنشأة.',
                  ),

                const SizedBox(height: 22),

                _buildField(
                  controller: _businessNameController,
                  label: 'اسم المنشأة',
                  icon: Icons.store,
                ),
                const SizedBox(height: 14),

                DropdownButtonFormField<String>(
                  value: _governorate,
                  isExpanded: true,
                  decoration: _decoration(
                    'المحافظة',
                    Icons.location_city,
                  ),
                  hint: const Text('اختر المحافظة'),
                  items: _governorates.map((governorate) {
                    return DropdownMenuItem(
                      value: governorate,
                      child: Text(governorate),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _governorate = value);
                  },
                  validator: (value) =>
                      value == null ? 'يرجى اختيار المحافظة' : null,
                ),
                const SizedBox(height: 14),

                _buildField(
                  controller: _addressController,
                  label: 'العنوان التفصيلي',
                  icon: Icons.location_on_outlined,
                ),
                const SizedBox(height: 14),

                _buildField(
                  controller: _phoneController,
                  label: 'رقم هاتف المنشأة',
                  icon: Icons.phone,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 14),

                _buildField(
                  controller: _whatsappController,
                  label: 'رقم WhatsApp (اختياري)',
                  icon: Icons.chat,
                  keyboardType: TextInputType.phone,
                  validator: (_) => null,
                ),

                const SizedBox(height: 24),

                SizedBox(
                  height: 54,
                  child: ElevatedButton(
                    onPressed:
                        _isSubmitting ? null : _submitApplication,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'إرسال طلب التسجيل',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _notice({
    required IconData icon,
    required String message,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E8),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: gold),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: darkGreen),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(height: 1.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _typeCard({
    required String title,
    required IconData icon,
    required String value,
  }) {
    final selected = _businessType == value;

    return InkWell(
      onTap: () => setState(() => _businessType = value),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: 17,
          horizontal: 3,
        ),
        decoration: BoxDecoration(
          color: selected ? darkGreen : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? gold : const Color(0xFFDCE8DF),
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 26,
              color: selected ? gold : green,
            ),
            const SizedBox(height: 7),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: selected ? Colors.white : darkGreen,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
