import 'package:flutter/material.dart';
import '../main.dart';
import '../l10n/app_locale.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: ['ar', 'ku', 'fa'].contains(Localizations.localeOf(context).languageCode) ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(tx(context, 'حول التطبيق'))),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 18),
              const Icon(Icons.trending_up, size: 76, color: IraqiExchangeApp.gold),
              const SizedBox(height: 18),
              Text(tx(context, 'البورصة العراقية'), textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: IraqiExchangeApp.darkGreen)),
              const SizedBox(height: 14),
              Text(tx(context, 'منصة لمتابعة العملات والأسواق والذهب.'), textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, height: 1.7)),
              const SizedBox(height: 18),
              Text(tx(context, 'تتيح لك البورصة العراقية متابعة أسعار العملات العالمية مقابل الدينار العراقي، والاطلاع على أسعار السوق المحلي في المدن العراقية، ومتابعة أسعار الذهب وحساب قيمته. كما توفر محولاً للعملات ودليلاً للصيرفات ومحلات الذهب ومنافذ توزيع الرواتب، مع إمكانية استخدام المفضلة والإشعارات لمتابعة ما يهمك.'),
                textAlign: TextAlign.start, style: const TextStyle(fontSize: 14, height: 1.8)),
              const SizedBox(height: 26),
              const Divider(),
              const SizedBox(height: 16),
              Text(tx(context, 'المؤسس والمطور: ضرغام وتوت'), textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: IraqiExchangeApp.darkGreen)),
            ],
          ),
        ),
      ),
    );
  }
}
