
import 'package:flutter/material.dart';

import 'screens/currency_screen.dart';
import 'screens/converter_screen.dart';
import 'screens/market_screen.dart';
import 'screens/gold_screen.dart';
import 'screens/gold_calculator_screen.dart';
import 'screens/shop_directory_screen.dart';
import 'screens/login_screen.dart';
import 'screens/about_screen.dart';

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
      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    HomeScreen(),
    CurrencyScreen(),
    ConverterScreen(),
    MarketScreen(),
    GoldScreen(),
    GoldCalculatorScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: IndexedStack(
          index: _selectedIndex,
          children: _pages,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          backgroundColor: Colors.white,
          indicatorColor:
              IraqiExchangeApp.green.withValues(alpha: 0.15),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'الرئيسية',
            ),
            NavigationDestination(
              icon: Icon(Icons.currency_exchange),
              label: 'العملات',
            ),
            NavigationDestination(
              icon: Icon(Icons.calculate_outlined),
              label: 'المحوّل',
            ),
            NavigationDestination(
              icon: Icon(Icons.show_chart),
              label: 'السوق',
            ),
            NavigationDestination(
              icon: Icon(Icons.workspace_premium_outlined),
              label: 'الذهب',
            ),
            NavigationDestination(
              icon: Icon(Icons.calculate),
              label: 'حاسبة الذهب',
            ),
          ],
        ),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'البورصة العراقية',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'تسجيل الدخول',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const LoginScreen(),
                ),
              );
            },
            icon: const Icon(Icons.account_circle_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: IraqiExchangeApp.darkGreen,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'أهلاً بك في البورصة العراقية',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'تابع العملات والأسواق والذهب من مكان واحد',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'خدمات التطبيق',
            style: TextStyle(
              color: IraqiExchangeApp.darkGreen,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _sectionCard(
            context,
            Icons.currency_exchange,
            'أسعار العملات',
            'متابعة أسعار العملات العالمية',
            const CurrencyScreen(),
          ),
          _sectionCard(
            context,
            Icons.calculate_outlined,
            'محول العملات',
            'التحويل بين العملات المدعومة',
            const ConverterScreen(),
          ),
          _sectionCard(
            context,
            Icons.show_chart,
            'السوق المحلي',
            'متابعة أسعار السوق العراقي',
            const MarketScreen(),
          ),
          _sectionCard(
            context,
            Icons.workspace_premium_outlined,
            'أسعار الذهب',
            'متابعة أسعار الذهب العالمية',
            const GoldScreen(),
          ),
          _sectionCard(
            context,
            Icons.calculate,
            'حاسبة الذهب',
            'احسب قيمة الذهب حسب السعر والوزن وأجرة الصياغة',
            const GoldCalculatorScreen(),
          ),
          _sectionCard(
            context,
            Icons.storefront_outlined,
            'دليل الصيرفات والصاغة',
            'الدخول إلى دليل المحلات المسجلة',
            const ShopDirectoryScreen(),
          ),
          _sectionCard(
            context,
            Icons.info_outline,
            'حول التطبيق',
            'معلومات عن التطبيق ومؤسسه ومطوره',
            const AboutScreen(),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    Widget page,
  ) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: CircleAvatar(
          backgroundColor:
              IraqiExchangeApp.green.withValues(alpha: 0.12),
          child: Icon(
            icon,
            color: IraqiExchangeApp.green,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(
          Icons.arrow_back_ios_new,
          size: 16,
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => page),
          );
        },
      ),
    );
  }
}
