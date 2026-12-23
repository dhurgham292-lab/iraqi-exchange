import 'package:flutter/material.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  ErrorWidget.builder = (FlutterErrorDetails details) => Material(
    color: Colors.white,
    child: Directionality(
      textDirection: TextDirection.rtl,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Text(
              'تعذر تشغيل واجهة التطبيق.\\n${details.exceptionAsString()}\\n\\nتفاصيل التشخيص:\\n${details.stack?.toString() ?? 'لا يتوفر مسار الخطأ'}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red, fontSize: 13),
            ),
          ),
        ),
      ),
    ),
  );
  runApp(const IraqiExchange());
}

const green = Color(0xFF123D30), gold = Color(0xFFD6AD55);

class IraqiExchange extends StatefulWidget {
  const IraqiExchange({super.key});
  @override State<IraqiExchange> createState() => _IraqiExchangeState();
}

class _IraqiExchangeState extends State<IraqiExchange> {
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  Locale locale = const Locale('ar');
  int tab = 0;
  bool price = true, general = true, account = true;
  String tr(String k) => (labels[locale.languageCode] ?? labels['ar']!)[k] ?? k;
  @override Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false, locale: locale, navigatorKey: navigatorKey,
    supportedLocales: const [Locale('ar'),Locale('en'),Locale('ku'),Locale('fa')],
    theme: ThemeData(useMaterial3:true,scaffoldBackgroundColor:Colors.white,colorScheme:ColorScheme.fromSeed(seedColor:green,primary:green,secondary:gold)),
    home: Directionality(textDirection: locale.languageCode=='en'?TextDirection.ltr:TextDirection.rtl,child:Scaffold(
      appBar: AppBar(backgroundColor:Colors.white,title:Text(tr('app'),style:const TextStyle(color:green,fontWeight:FontWeight.bold)),actions:[
        IconButton(onPressed:()=>page(tr('notifications')),icon:const Icon(Icons.notifications_none,color:gold)),
        IconButton(onPressed:()=>page(tr('favorites')),icon:const Icon(Icons.favorite_border,color:gold)),
      ]),
      body: IndexedStack(index:tab,children:[home(),simple(tr('account')),settings(),simple(tr('about'))]),
      bottomNavigationBar: SafeArea(top: false, child: Container(
        decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Color(0xFFE7E7E7)))),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: green,
          unselectedItemColor: Colors.grey,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          unselectedLabelStyle: const TextStyle(fontSize: 11),
          showSelectedLabels: true,
          showUnselectedLabels: true,
          currentIndex: tab,
          onTap: (v) => setState(() => tab = v),
          items: [
            BottomNavigationBarItem(icon: const Icon(Icons.home_outlined), activeIcon: const Icon(Icons.home), label: tr('home')),
            BottomNavigationBarItem(icon: const Icon(Icons.person_outline), activeIcon: const Icon(Icons.person), label: tr('account')),
            BottomNavigationBarItem(icon: const Icon(Icons.settings_outlined), activeIcon: const Icon(Icons.settings), label: tr('settings')),
            BottomNavigationBarItem(icon: const Icon(Icons.info_outline), activeIcon: const Icon(Icons.info), label: tr('about')),
          ],
        ),
      )),
    )),
  );
  Widget home()=>ListView(padding:const EdgeInsets.all(16),children:[
    panel(Text(tr('welcome'),style:const TextStyle(color:gold,fontSize:20,fontWeight:FontWeight.bold))),
    const SizedBox(height:12),
    panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(tr('dollar'),style:const TextStyle(color:gold,fontWeight:FontWeight.bold,fontSize:17)),
      const SizedBox(height:12),Row(children:[Expanded(child:priceBox(tr('buy'))),Expanded(child:priceBox(tr('sell')))]),
      const SizedBox(height:8),Text(tr('pending'),style:const TextStyle(color:Colors.white70,fontSize:12)),
    ])),
    const SizedBox(height:16),
    for(final x in [('global',Icons.public),('local',Icons.location_city),('gold',Icons.workspace_premium),('markets',Icons.storefront),('converter',Icons.currency_exchange)])
      Padding(padding:const EdgeInsets.only(bottom:9),child:InkWell(onTap:()=>page(tr(x.$1)),child:panel(Row(children:[Icon(x.$2,color:gold),const SizedBox(width:12),Expanded(child:Text(tr(x.$1),style:const TextStyle(color:gold,fontWeight:FontWeight.w600))),const Icon(Icons.chevron_left,color:gold)])))),
  ]);
  Widget priceBox(String s)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(s,style:const TextStyle(color:gold)),const Text('—',style:TextStyle(color:Colors.white,fontSize:22,fontWeight:FontWeight.bold))]);
  Widget panel(Widget child)=>Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:green,borderRadius:BorderRadius.circular(13)),child:child);
  Widget settings()=>ListView(padding:const EdgeInsets.all(16),children:[
    item('accountSettings',Icons.manage_accounts,()=>page(tr('accountSettings'))),
    item('language',Icons.language,chooseLanguage),
    toggle('priceAlerts',price,(v)=>setState(()=>price=v)),
    toggle('generalAlerts',general,(v)=>setState(()=>general=v)),
    toggle('accountAlerts',account,(v)=>setState(()=>account=v)),
    item('about',Icons.info_outline,()=>page(tr('aboutText'))),
    item('privacy',Icons.privacy_tip_outlined,()=>page(tr('privacyText'))),
    item('support',Icons.support_agent,()=>page(tr('supportText'))),
  ]);
  Widget item(String k,IconData i,VoidCallback f)=>Card(color:green,elevation:0,child:ListTile(onTap:f,leading:Icon(i,color:gold),title:Text(tr(k),style:const TextStyle(color:gold)),trailing:const Icon(Icons.chevron_left,color:gold)));
  Widget toggle(String k,bool v,ValueChanged<bool> f)=>Card(color:green,elevation:0,child:SwitchListTile(value:v,onChanged:f,activeColor:gold,title:Text(tr(k),style:const TextStyle(color:gold))));
  Widget simple(String s)=>Center(child:Text(s,style:const TextStyle(color:green,fontSize:19,fontWeight:FontWeight.bold)));
  void page(String s) {
    navigatorKey.currentState?.push(MaterialPageRoute(
      builder: (_) => Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(backgroundColor: Colors.white, foregroundColor: green, title: Text(s)),
        body: simple(s),
      ),
    ));
  }
  void chooseLanguage() async {
    final navContext = navigatorKey.currentContext;
    if (navContext == null) return;
    final v = await showModalBottomSheet<String>(
      context: navContext,
      builder: (c) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final e in {'ar':'العربية','en':'English','ku':'کوردی','fa':'فارسی'}.entries)
            ListTile(title: Text(e.value), onTap: () => Navigator.pop(c, e.key)),
        ],
      ),
    );
    if (v != null && mounted) setState(() => locale = Locale(v));
  }
}

const labels={
'ar':{'app':'البورصة العراقية','welcome':'مرحباً بك في البورصة العراقية','dollar':'سعر الدولار مقابل الدينار العراقي','buy':'شراء','sell':'بيع','pending':'آخر تحديث: بانتظار بيانات المصدر','global':'السوق العالمي','local':'السوق المحلي','gold':'أسعار الذهب','markets':'الأسواق','converter':'محول العملات','home':'الرئيسية','account':'الحساب','settings':'الإعدادات','about':'حول التطبيق','notifications':'الإشعارات','favorites':'المفضلة','accountSettings':'إعدادات الحساب','language':'لغة التطبيق','priceAlerts':'تنبيهات الأسعار','generalAlerts':'التنبيهات العامة','accountAlerts':'إشعارات الحساب','privacy':'سياسة الخصوصية','support':'التواصل والدعم الفني','aboutText':'تطبيق البورصة العراقية لمتابعة أسعار الصرف والعملات والذهب والأسواق.\nالمؤسس والمطور: ضرغام وتوت','privacyText':'سياسة الخصوصية','supportText':'التواصل والدعم الفني'},
'en':{'app':'Iraqi Exchange','welcome':'Welcome to Iraqi Exchange','dollar':'USD / IQD','buy':'Buy','sell':'Sell','pending':'Last update: waiting for data','global':'Global Market','local':'Local Market','gold':'Gold Prices','markets':'Markets','converter':'Currency Converter','home':'Home','account':'Account','settings':'Settings','about':'About','notifications':'Notifications','favorites':'Favorites','accountSettings':'Account Settings','language':'App Language','priceAlerts':'Price Alerts','generalAlerts':'General Notifications','accountAlerts':'Account Notifications','privacy':'Privacy Policy','support':'Contact & Support','aboutText':'Iraqi Exchange app. Founder and developer: Dhurgham Watout','privacyText':'Privacy Policy','supportText':'Technical Support'},
'ku':{'app':'بازرگانی عێراق','welcome':'بەخێربێیت','dollar':'نرخی دۆلار بەرامبەر دینار','buy':'کڕین','sell':'فرۆشتن','pending':'دوایین نوێکردنەوە: چاوەڕوانی داتا','global':'بازاڕی جیهانی','local':'بازاڕی ناوخۆیی','gold':'نرخی زێڕ','markets':'بازاڕەکان','converter':'گۆڕینی دراو','home':'سەرەکی','account':'هەژمار','settings':'ڕێکخستنەکان','about':'دەربارە','notifications':'ئاگادارکردنەوەکان','favorites':'دڵخوازەکان','accountSettings':'ڕێکخستنی هەژمار','language':'زمانی ئەپ','priceAlerts':'ئاگادارکردنەوەی نرخ','generalAlerts':'ئاگادارکردنەوەی گشتی','accountAlerts':'ئاگادارکردنەوەی هەژمار','privacy':'پاراستنی تایبەتمەندی','support':'پەیوەندی و پشتگیری','aboutText':'دامەزرێنەر و گەشەپێدەر: ضرغام وتوت','privacyText':'سیاسەتی تایبەتمەندی','supportText':'پشتگیری'},
'fa':{'app':'بورس عراق','welcome':'به بورس عراق خوش آمدید','dollar':'قیمت دلار در برابر دینار عراق','buy':'خرید','sell':'فروش','pending':'آخرین به‌روزرسانی: در انتظار داده','global':'بازار جهانی','local':'بازار محلی','gold':'قیمت طلا','markets':'بازارها','converter':'تبدیل ارز','home':'خانه','account':'حساب','settings':'تنظیمات','about':'درباره برنامه','notifications':'اعلان‌ها','favorites':'علاقه‌مندی‌ها','accountSettings':'تنظیمات حساب','language':'زبان برنامه','priceAlerts':'هشدار قیمت','generalAlerts':'اعلان‌های عمومی','accountAlerts':'اعلان‌های حساب','privacy':'حریم خصوصی','support':'تماس و پشتیبانی','aboutText':'بنیان‌گذار و توسعه‌دهنده: ضرغام وتوت','privacyText':'سیاست حریم خصوصی','supportText':'پشتیبانی فنی'}
};
