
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
    final services = [
      _ServiceItem(
        icon: Icons.currency_exchange,
        title: 'أسعار العملات',
        subtitle: 'العملات العالمية',
        page: const CurrencyScreen(),
      ),
      _ServiceItem(
        icon: Icons.calculate_outlined,
        title: 'محول العملات',
        subtitle: 'التحويل بين العملات',
        page: const ConverterScreen(),
      ),
      _ServiceItem(
        icon: Icons.show_chart,
        title: 'السوق المحلي',
        subtitle: 'أسعار السوق العراقي',
        page: const MarketScreen(),
      ),
      _ServiceItem(
        icon: Icons.workspace_premium_outlined,
        title: 'أسعار الذهب',
        subtitle: 'متابعة أسعار الذهب',
        page: const GoldScreen(),
      ),
      _ServiceItem(
        icon: Icons.calculate,
        title: 'حاسبة الذهب',
        subtitle: 'حساب قيمة الذهب',
        page: const GoldCalculatorScreen(),
      ),
      _ServiceItem(
        icon: Icons.storefront_outlined,
        title: 'دليل الصيرفات والصاغة',
        subtitle: 'دليل المحلات المسجلة',
        page: const ShopDirectoryScreen(),
      ),
      _ServiceItem(
        icon: Icons.info_outline,
        title: 'حول التطبيق',
        subtitle: 'معلومات التطبيق',
        page: const AboutScreen(),
      ),
    ];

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
      body: LayoutBuilder(
        builder: (context, constraints) {
          final screenWidth = constraints.maxWidth;
          final columns = screenWidth >= 600 ? 3 : 2;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'أهلاً بك في البورصة العراقية',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: IraqiExchangeApp.darkGreen,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'كل الأسواق والخدمات في مكان واحد',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'خدمات التطبيق',
                  style: TextStyle(
                    color: IraqiExchangeApp.darkGreen,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 9),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: services.length,
                  gridDelegate:
                      SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: columns == 2 ? 1.48 : 1.35,
                  ),
                  itemBuilder: (context, index) {
                    final service = services[index];

                    return _serviceCard(context, service);
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _serviceCard(
    BuildContext context,
    _ServiceItem service,
  ) {
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => service.page,
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 6,
            vertical: 9,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor:
                    IraqiExchangeApp.green.withValues(alpha: 0.12),
                child: Icon(
                  service.icon,
                  color: IraqiExchangeApp.green,
                  size: 23,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                service.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: IraqiExchangeApp.darkGreen,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                service.subtitle,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ServiceItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget page;

  const _ServiceItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.page,
  });
}
