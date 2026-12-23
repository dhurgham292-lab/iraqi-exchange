
import 'package:flutter/material.dart';
import 'l10n/app_locale.dart';

import 'screens/currency_screen.dart';
import 'screens/converter_screen.dart';
import 'screens/market_screen.dart';
import 'screens/gold_screen.dart';
import 'screens/gold_calculator_screen.dart';
import 'screens/shop_directory_screen.dart';
import 'screens/login_screen.dart';
import 'screens/about_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/settings_screen.dart';
import 'services/notification_service.dart';
import 'services/exchange_rate_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppLocale.load();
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
    return ValueListenableBuilder<Locale>(
      valueListenable: AppLocale.notifier,
      builder: (context, locale, _) => MaterialApp(
      locale: locale,
      supportedLocales: const [Locale('ar'), Locale('en'), Locale('ku'), Locale('fa')],
      builder: (context, child) => Directionality(
        textDirection: ['ar', 'ku', 'fa'].contains(locale.languageCode) ? TextDirection.rtl : TextDirection.ltr,
        child: child ?? const SizedBox.shrink(),
      ),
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
    ));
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
    NotificationsScreen(),
    FavoritesScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: ['ar', 'ku', 'fa'].contains(Localizations.localeOf(context).languageCode) ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: SafeArea(
          top: false,
          child: IndexedStack(
            index: _selectedIndex,
            children: _pages,
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            setState(() => _selectedIndex = index);
          },
          backgroundColor: Colors.white,
          indicatorColor:
              IraqiExchangeApp.green.withValues(alpha: 0.15),
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: tx(context, 'الرئيسية'),
            ),
            NavigationDestination(
              icon: Icon(Icons.notifications_none),
              selectedIcon: Icon(Icons.notifications),
              label: tx(context, 'الإشعارات'),
            ),
            NavigationDestination(
              icon: Icon(Icons.favorite_border),
              selectedIcon: Icon(Icons.favorite),
              label: tx(context, 'المفضلة'),
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings),
              label: tx(context, 'الإعدادات'),
            ),
          ],
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _unreadCount = 0;
  bool _loadingNotifications = false;
  final ExchangeRateService _exchangeRateService = ExchangeRateService();
  Map<String, dynamic> _homeDollarRates = {};
  bool _loadingDollar = true;

  @override
  void initState() {
    super.initState();
    _loadUnreadCount();
    _loadHomeDollar();
  }

  Future<void> _loadHomeDollar() async {
    try {
      final rates = await _exchangeRateService.fetchRates();
      if (!mounted) return;
      setState(() {
        _homeDollarRates = rates;
        _loadingDollar = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingDollar = false);
    }
  }

  String _homePrice(dynamic value) {
    if (value is! num) return 'غير متوفر';
    return value.toStringAsFixed(2);
  }

  Widget _homeDollarCard() {
    return Card(
      color: IraqiExchangeApp.darkGreen,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              tx(context, 'الدولار الأمريكي مقابل الدينار العراقي'),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 12),
            if (_loadingDollar)
              const Center(child: SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)))
            else if (_homeDollarRates.isEmpty)
              Row(
                children: [
                  const Expanded(child: Text('تعذر تحميل سعر الدولار', style: TextStyle(color: Colors.white70))),
                  IconButton(onPressed: _loadHomeDollar, icon: const Icon(Icons.refresh, color: Colors.white)),
                ],
              )
            else
              Row(
                children: [
                  Expanded(child: Column(children: [
                    const Text('شراء الصيرفة', style: TextStyle(color: Colors.white70, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text('${_homePrice(_homeDollarRates['USD_BUY'])} د.ع', style: const TextStyle(color: IraqiExchangeApp.gold, fontWeight: FontWeight.bold, fontSize: 17)),
                  ])),
                  Container(width: 1, height: 38, color: Colors.white24),
                  Expanded(child: Column(children: [
                    const Text('بيع الصيرفة', style: TextStyle(color: Colors.white70, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text('${_homePrice(_homeDollarRates['USD_SELL'])} د.ع', style: const TextStyle(color: IraqiExchangeApp.gold, fontWeight: FontWeight.bold, fontSize: 17)),
                  ])),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _loadUnreadCount() async {
    if (_loadingNotifications) return;
    _loadingNotifications = true;

    try {
      final notifications =
          await NotificationService.getNotifications(limit: 100);

      final count = notifications.where((entry) {
        return entry['is_read'] != true && entry['read_at'] == null;
      }).length;

      if (mounted) {
        setState(() => _unreadCount = count);
      }
    } catch (_) {
      // يبقى التطبيق يعمل حتى عند تعذر تحميل الإشعارات.
    } finally {
      _loadingNotifications = false;
    }
  }

  void _openNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const NotificationsScreen(),
      ),
    ).then((_) => _loadUnreadCount());
  }

  void _openPage(Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    final services = [
      _ServiceItem(
        icon: Icons.currency_exchange,
        title: tx(context, 'أسعار العملات'),
        subtitle: tx(context, 'العملات العالمية'),
        page: const CurrencyScreen(),
      ),
      _ServiceItem(
        icon: Icons.calculate_outlined,
        title: tx(context, 'محول العملات'),
        subtitle: tx(context, 'التحويل بين العملات'),
        page: const ConverterScreen(),
      ),
      _ServiceItem(
        icon: Icons.show_chart,
        title: tx(context, 'السوق المحلي'),
        subtitle: tx(context, 'أسعار السوق العراقي'),
        page: const MarketScreen(),
      ),
      _ServiceItem(
        icon: Icons.workspace_premium_outlined,
        title: tx(context, 'أسعار الذهب'),
        subtitle: tx(context, 'متابعة أسعار الذهب'),
        page: const GoldScreen(),
      ),
      _ServiceItem(
        icon: Icons.calculate,
        title: tx(context, 'حاسبة الذهب'),
        subtitle: tx(context, 'حساب قيمة الذهب'),
        page: const GoldCalculatorScreen(),
      ),
      _ServiceItem(
        icon: Icons.storefront_outlined,
        title: tx(context, 'دليل الأعمال'),
        subtitle: tx(context, 'الصيرفات والصاغة ومنافذ الرواتب'),
        page: const ShopDirectoryScreen(),
      ),
      _ServiceItem(
        icon: Icons.info_outline,
        title: tx(context, 'حول التطبيق'),
        subtitle: tx(context, 'معلومات التطبيق'),
        page: const AboutScreen(),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          tx(context, 'البورصة العراقية'),
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: tx(context, 'الإشعارات'),
            onPressed: _openNotifications,
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.notifications_outlined, size: 27),
                if (_unreadCount > 0)
                  Positioned(
                    top: -5,
                    left: -7,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      constraints: const BoxConstraints(
                        minWidth: 17,
                        minHeight: 17,
                      ),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        _unreadCount > 99 ? '99+' : '$_unreadCount',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: tx(context, 'تسجيل الدخول'),
            onPressed: () => _openPage(const LoginScreen()),
            icon: const Icon(Icons.account_circle_outlined),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _WelcomeCard(),
                const SizedBox(height: 12),
                _homeDollarCard(),
                const SizedBox(height: 18),
                Text(
                  tx(context, 'خدمات التطبيق'),
                  style: TextStyle(
                    color: IraqiExchangeApp.darkGreen,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                ...services.map((service) => Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: _serviceCard(context, service),
                )),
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
    return SizedBox(
      height: 52,
      child: Card(
        color: Colors.white,
        elevation: 1,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openPage(service.page),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                service.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: IraqiExchangeApp.darkGreen,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 18,
      ),
      decoration: BoxDecoration(
        color: IraqiExchangeApp.darkGreen,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: IraqiExchangeApp.gold,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            tx(context, 'أهلاً بك في البورصة العراقية'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 12),
          Text(
            tx(context, 'أسعارك وأسواقك العراقية في مكان واحد'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
              height: 1.6,
            ),
          ),
          SizedBox(height: 10),
          Text(
            tx(context, 'نغطي أسواق جميع محافظات العراق'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: IraqiExchangeApp.gold,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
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
