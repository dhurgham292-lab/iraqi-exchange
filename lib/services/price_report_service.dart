
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../services/price_report_service.dart';

class PriceReportScreen extends StatefulWidget {
  final String businessId;

  const PriceReportScreen({
    super.key,
    required this.businessId,
  });

  @override
  State<PriceReportScreen> createState() =>
      _PriceReportScreenState();
}

class _PriceReportScreenState extends State<PriceReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();

  PlatformFile? _receipt;
  bool _isSending = false;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickReceipt() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      withData: true,
    );

    if (result == null || result.files.isEmpty) return;

    final file = result.files.first;

    if (file.bytes == null || file.bytes!.isEmpty) {
      _showMessage('تعذر قراءة الملف، حاول اختياره مرة أخرى');
      return;
    }

    if (file.size > 10 * 1024 * 1024) {
      _showMessage('حجم الملف يجب ألا يتجاوز 10 ميغابايت');
      return;
    }

    setState(() {
      _receipt = file;
    });
  }

  Future<void> _submitReport() async {
    if (!_formKey.currentState!.validate()) return;

    if (_receipt == null || _receipt!.bytes == null) {
      _showMessage('يجب إرفاق فاتورة أو إيصال');
      return;
    }

    setState(() => _isSending = true);

    try {
      await PriceReportService.submitReport(
        businessId: widget.businessId,
        description: _descriptionController.text.trim(),
        receiptFileName: _receipt!.name,
        receiptBytes: _receipt!.bytes!,
      );

      if (!mounted) return;

      _showMessage('تم إرسال البلاغ بنجاح');
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    const darkGreen = Color(0xFF123D30);
    const gold = Color(0xFFD6AD55);

    return Scaffold(
      appBar: AppBar(
        title: const Text('الإبلاغ عن سعر'),
        backgroundColor: darkGreen,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.report_problem_outlined,
                  size: 65,
                  color: gold,
                ),
                const SizedBox(height: 16),
                const Text(
                  'الإبلاغ عن سعر غير صحيح',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: darkGreen,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'ساعدنا في الحفاظ على دقة الأسعار. '
                  'يرجى توضيح المشكلة وإرفاق فاتورة أو إيصال '
                  'يثبت السعر الصحيح.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 25),

                TextFormField(
                  controller: _descriptionController,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'تفاصيل البلاغ',
                    hintText: 'اكتب السعر الظاهر والسعر الصحيح...',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'يرجى كتابة تفاصيل البلاغ';
                    }

                    if (value.trim().length < 10) {
                      return 'يرجى توضيح البلاغ بشكل أكبر';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 20),

                OutlinedButton.icon(
                  onPressed: _isSending ? null : _pickReceipt,
                  icon: const Icon(Icons.attach_file),
                  label: Text(
                    _receipt == null
                        ? 'إرفاق الفاتورة أو الإيصال'
                        : 'تغيير المرفق',
                  ),
                ),

                if (_receipt != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.insert_drive_file,
                          color: darkGreen,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _receipt!.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          onPressed: _isSending
                              ? null
                              : () => setState(() => _receipt = null),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 10),
                const Text(
                  'الملفات المدعومة: JPG وPNG وPDF. '
                  'الحد الأقصى للحجم 10 ميغابايت.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 28),

                ElevatedButton(
                  onPressed: _isSending ? null : _submitReport,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: darkGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  child: _isSending
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'إرسال البلاغ',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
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
}
