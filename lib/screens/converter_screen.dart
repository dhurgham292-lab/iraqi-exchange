
import 'package:flutter/material.dart';
import '../l10n/app_locale.dart';
import '../services/exchange_rate_service.dart';
import '../services/currency_converter.dart';
import '../data/currencies.dart';

class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key});

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  final ExchangeRateService _rateService = ExchangeRateService();
  final CurrencyConverter _converter = CurrencyConverter();
  final TextEditingController _amountController =
      TextEditingController(text: '1');

  Map<String, dynamic> _rates = {};
  String _fromCurrency = 'USD';
  String _toCurrency = 'IQD';
  double? _result;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadRates();
  }

  Future<void> _loadRates() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final rates = await _rateService.fetchRates();

      if (!mounted) return;

      setState(() {
        _rates = rates;
        _loading = false;
      });

      _convert();
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = 'تعذر تحميل أسعار العملات';
      });
    }
  }

  void _convert() {
    final amount = double.tryParse(
      _amountController.text.trim(),
    );

    if (amount == null || amount < 0 || _rates.isEmpty) {
      setState(() {
        _result = null;
      });
      return;
    }

    try {
      final result = _converter.convert(
        amount: amount,
        fromCurrency: _fromCurrency,
        toCurrency: _toCurrency,
        rates: _rates,
      );

      setState(() {
        _result = result;
      });
    } catch (_) {
      setState(() {
        _result = null;
      });
    }
  }

  void _swapCurrencies() {
    setState(() {
      final oldFrom = _fromCurrency;
      _fromCurrency = _toCurrency;
      _toCurrency = oldFrom;
    });

    _convert();
  }

  Widget _currencyDropdown({
    required String value,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      decoration: const InputDecoration(
        border: OutlineInputBorder(),
        labelText: 'العملة',
      ),
      items: supportedCurrencies.map((currency) {
        return DropdownMenuItem(
          value: currency.code,
          child: Text(
            '${currency.name} (${currency.code})',
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tx(context, 'محول العملات')),
      ),
      body: Directionality(
        textDirection: ['ar', 'ku', 'fa'].contains(Localizations.localeOf(context).languageCode) ? TextDirection.rtl : TextDirection.ltr,
        child: _loading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : _error != null
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_error!),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _loadRates,
                          child: Text(tx(context, 'إعادة المحاولة')),
                        ),
                      ],
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      const Text(
                        tx(context, 'حوّل بين العملات بسهولة'),
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF123D30),
                        ),
                      ),
                      const SizedBox(height: 24),
                      TextField(
                        controller: _amountController,
                        keyboardType:
                            const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: tx(context, 'المبلغ'),
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.payments_outlined),
                        ),
                        onChanged: (_) => _convert(),
                      ),
                      const SizedBox(height: 18),
                      _currencyDropdown(
                        value: _fromCurrency,
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() {
                            _fromCurrency = value;
                          });
                          _convert();
                        },
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: IconButton.filled(
                          onPressed: _swapCurrencies,
                          icon: const Icon(Icons.swap_vert),
                          style: IconButton.styleFrom(
                            backgroundColor:
                                const Color(0xFF16865B),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _currencyDropdown(
                        value: _toCurrency,
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() {
                            _toCurrency = value;
                          });
                          _convert();
                        },
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: const Color(0xFF123D30),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              tx(context, 'نتيجة التحويل'),
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _result == null
                                  ? tx(context, 'أدخل مبلغاً صحيحاً')
                                  : '${_result!.toStringAsFixed(4)} $_toCurrency',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFFD6AD55),
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      OutlinedButton.icon(
                        onPressed: _loadRates,
                        icon: const Icon(Icons.refresh),
                        label: Text(tx(context, 'تحديث أسعار التحويل')),
                      ),
                    ],
                  ),
      ),
    );
  }
}
