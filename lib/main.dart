import 'package:flutter/material.dart';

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
    NotificationsScreen(),
    FavoritesScreen(),
    SettingsScreen(),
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
            setState(() => _selectedIndex = index);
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
              icon: Icon(Icons.notifications_none),
              selectedIcon: Icon(Icons.notifications),
              label: 'الإشعارات',
            ),
            NavigationDestination(
              icon: Icon(Icons.favorite_border),
              selectedIcon: Icon(Icons.favorite),
              label: 'المفضلة',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings),
              label: 'الإعدادات',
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

  @override
  void initState() {
    super.initState();
    _loadUnreadCount();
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
        title: 'دليل الأعمال',
        subtitle: 'الصيرفات والصاغة ومنافذ الرواتب',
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
            tooltip: 'الإشعارات',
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
            tooltip: 'تسجيل الدخول',
            onPressed: () => _openPage(const LoginScreen()),
            icon: const Icon(Icons.account_circle_outlined),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 600 ? 3 : 2;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _WelcomeCard(),
                const SizedBox(height: 18),
                const Text(
                  'خدمات التطبيق',
                  style: TextStyle(
                    color: IraqiExchangeApp.darkGreen,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: services.length,
                  gridDelegate:
                      SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: columns == 2 ? 1.42 : 1.3,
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
        onTap: () => _openPage(service.page),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 7,
            vertical: 10,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 23,
                backgroundColor:
                    IraqiExchangeApp.green.withValues(alpha: 0.12),
                child: Icon(
                  service.icon,
                  color: IraqiExchangeApp.green,
                  size: 24,
                ),
              ),
              const SizedBox(height: 8),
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
                maxLines: 2,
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

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 17,
      ),
      decoration: BoxDecoration(
        color: IraqiExchangeApp.darkGreen,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: IraqiExchangeApp.gold,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'أهلاً بك في البورصة العراقية',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 9),
                Text(
                  'أسعارك وأسواقك العراقية في مكان واحد',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    height: 1.6,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'نغطي أسواق جميع محافظات العراق',
                  style: TextStyle(
                    color: IraqiExchangeApp.gold,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const SizedBox(
            width: 82,
            height: 112,
            child: CustomPaint(
              painter: _IraqFlagMapPainter(),
            ),
          ),
        ],
      ),
    );
  }
}

class _IraqFlagMapPainter extends CustomPainter {
  const _IraqFlagMapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * .19, size.height * .08)
      ..lineTo(size.width * .38, size.height * .04)
      ..lineTo(size.width * .48, size.height * .12)
      ..lineTo(size.width * .70, size.height * .10)
      ..lineTo(size.width * .83, size.height * .22)
      ..lineTo(size.width * .78, size.height * .35)
      ..lineTo(size.width * .91, size.height * .48)
      ..lineTo(size.width * .78, size.height * .62)
      ..lineTo(size.width * .73, size.height * .78)
      ..lineTo(size.width * .59, size.height * .94)
      ..lineTo(size.width * .48, size.height * .84)
      ..lineTo(size.width * .39, size.height * .68)
      ..lineTo(size.width * .26, size.height * .59)
      ..lineTo(size.width * .16, size.height * .42)
      ..lineTo(size.width * .08, size.height * .28)
      ..close();

    canvas.save();
    canvas.clipPath(path);

    final stripeHeight = size.height / 3;

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, stripeHeight),
      Paint()..color = const Color(0xFFCE1126),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, stripeHeight, size.width, stripeHeight),
      Paint()..color = Colors.white,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, stripeHeight * 2, size.width, stripeHeight),
      Paint()..color = Colors.black,
    );

    final greenPaint = Paint()
      ..color = const Color(0xFF16865B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final star = Path()
      ..moveTo(size.width * .48, size.height * .38)
      ..lineTo(size.width * .51, size.height * .45)
      ..lineTo(size.width * .58, size.height * .45)
      ..lineTo(size.width * .52, size.height * .50)
      ..lineTo(size.width * .54, size.height * .57)
      ..lineTo(size.width * .48, size.height * .53)
      ..lineTo(size.width * .42, size.height * .57)
      ..lineTo(size.width * .44, size.height * .50)
      ..lineTo(size.width * .38, size.height * .45)
      ..lineTo(size.width * .45, size.height * .45)
      ..close();

    canvas.drawPath(star, greenPaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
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
