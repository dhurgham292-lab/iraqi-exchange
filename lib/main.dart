
import 'package:flutter/material.dart';

void main() {
  runApp(const IraqiExchangeApp());
}

class IraqiExchangeApp extends StatelessWidget {
  const IraqiExchangeApp({super.key});

  static const Color darkGreen = Color(0xFF123D30);
  static const Color green = Color(0xFF16865B);
  static const Color gold = Color(0xFFD6AD55);
  static const Color lightBackground = Color(0xFFF1F7F3);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'البورصة العراقية',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: lightBackground,
        colorScheme: ColorScheme.fromSeed(
          seedColor: green,
          primary: green,
          secondary: gold,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: darkGreen,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'البورصة العراقية',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: IraqiExchangeApp.darkGreen,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'مرحباً بك في البورصة العراقية',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'أسعار العملات والذهب والأسواق المحلية',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'الأقسام الرئيسية',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: IraqiExchangeApp.darkGreen,
              ),
            ),
            const SizedBox(height: 14),
            _buildSection(
              Icons.currency_exchange,
              'أسعار العملات',
              'أسعار الشراء والبيع',
            ),
            _buildSection(
              Icons.calculate_outlined,
              'محول العملات',
              'التحويل بين العملات المدعومة',
            ),
            _buildSection(
              Icons.show_chart,
              'الأسواق المحلية',
              'متابعة أسعار السوق العراقي',
            ),
            _buildSection(
              Icons.workspace_premium_outlined,
              'أسعار الذهب',
              'متابعة أسعار الذهب',
            ),
            _buildSection(
              Icons.storefront_outlined,
              'دليل الصيرفات والصاغة',
              'دليل المحلات المسجلة',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    IconData icon,
    String title,
    String subtitle,
  ) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: IraqiExchangeApp.green.withValues(alpha: 0.12),
          child: Icon(
            icon,
            color: IraqiExchangeApp.green,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_back_ios_new, size: 16),
      ),
    );
  }
}
