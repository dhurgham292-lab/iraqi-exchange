import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppLocale {
  AppLocale._();
  static final ValueNotifier<Locale> notifier = ValueNotifier(const Locale('ar'));
  static const String preferenceKey = 'app_language';

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(preferenceKey) ?? 'ar';
    notifier.value = Locale(['ar', 'en', 'ku', 'fa'].contains(code) ? code : 'ar');
  }

  static Future<void> set(String code) async {
    if (!['ar', 'en', 'ku', 'fa'].contains(code)) return;
    notifier.value = Locale(code);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(preferenceKey, code);
  }
}

const Map<String, Map<String, String>> _translations = {
  'en': {
    'البورصة العراقية':'Iraqi Exchange','الرئيسية':'Home','الإشعارات':'Notifications','المفضلة':'Favorites','الإعدادات':'Settings',
    'تعذر تحميل أسعار العملات. حاول مرة أخرى.':'Unable to load currency rates. Please try again.',
    'غير متوفر':'Unavailable',
    'الدولار الأمريكي مقابل الدينار العراقي':'US dollar against Iraqi dinar',
    'شراء الصيرفة':'Exchange office buy',
    'بيع الصيرفة':'Exchange office sell',
    'أسعار العملات':'Currency Rates',
    'تحديث الأسعار':'Refresh rates',
    'إعادة المحاولة':'Try again',
    'العملات العالمية مقابل الدينار العراقي':'World currencies against the Iraqi dinar',
    'محول العملات':'Currency Converter',
    'حوّل بين العملات بسهولة':'Convert currencies easily',
    'المبلغ':'Amount',
    'نتيجة التحويل':'Conversion result',
    'أدخل مبلغاً صحيحاً':'Enter a valid amount',
    'تحديث أسعار التحويل':'Refresh conversion rates',
    'أسعار الذهب في العراق':'Gold Prices in Iraq',
    'حاسبة الذهب':'Gold Calculator',
    'أسعار الذهب بالدينار العراقي':'Gold prices in Iraqi dinars',
    'أسعار الغرام والمثقال حسب بيانات السوق المتاحة':'Gram and mithqal prices based on available market data',
    'ذهب عيار 24':'24-karat gold',
    'سعر الغرام الواحد':'Price per gram',
    'ذهب عيار 21':'21-karat gold',
    'مثقال ذهب عيار 24':'24-karat gold mithqal',
    'المثقال = 5 غرامات':'One mithqal = 5 grams',
    'مثقال ذهب عيار 21':'21-karat gold mithqal',
    'العملة':'Currency',
    'اليورو':'Euro',
    'الجنيه الإسترليني':'British pound',
    'الليرة التركية':'Turkish lira',
    'الريال السعودي':'Saudi riyal',
    'الدرهم الإماراتي':'UAE dirham',
    'الين الياباني':'Japanese yen',
    'اليوان الصيني':'Chinese yuan',
    'الدينار الكويتي':'Kuwaiti dinar',
    'أسعار العملات':'Currency Rates','العملات العالمية':'World currencies','محول العملات':'Currency Converter','التحويل بين العملات':'Convert currencies',
    'السوق المحلي':'Local Market','أسعار السوق العراقي':'Iraqi Market Prices','أسعار السوق العراقي':'Iraqi Market Prices','أسعار السوق العراقي':'Iraqi Market Prices',
    'أسعار السوق العراقي':'Iraqi Market Prices','أسعار السوق العراقي':'Iraqi Market Prices','أسعار السوق العراقي':'Iraqi Market Prices',
    'أسعار الذهب':'Gold Prices','متابعة أسعار الذهب':'Track gold prices','حاسبة الذهب':'Gold Calculator','حساب قيمة الذهب':'Calculate gold value',
    'دليل الأعمال':'Business Directory','الصيرفات والصاغة ومنافذ الرواتب':'Exchange offices, gold shops and salary outlets','حول التطبيق':'About the App',
    'معلومات التطبيق':'App information','خدمات التطبيق':'App Services','أهلاً بك في البورصة العراقية':'Welcome to Iraqi Exchange',
    'أسعارك وأسواقك العراقية في مكان واحد':'Your Iraqi prices and markets in one place','نغطي أسواق جميع محافظات العراق':'Markets across all Iraqi governorates',
    'تسجيل الدخول':'Sign in','حول التطبيق':'About the App','سياسة الخصوصية':'Privacy Policy','التواصل والدعم الفني':'Contact & Support',
    'الحساب الشخصي':'Account','الملف الشخصي والحساب':'Profile and Account','بيانات الحساب ونوع المستخدم':'Account details and user type',
    'الدخول إلى حسابك أو إنشاء حساب':'Sign in or create an account','تنبيهات الأسعار':'Price Alerts','تنبيهات تغير أسعار العملات والمنشآت':'Currency and business price change alerts',
    'الإشعارات العامة':'General Notifications','الأخبار والتنبيهات العامة':'News and general alerts','إشعارات الحساب':'Account Notifications',
    'الاشتراكات وحالة الحساب':'Subscriptions and account status','معلومات ومساعدة':'Information & Help','معلومات البورصة العراقية':'Iraqi Exchange information',
    'المساعدة والاستفسارات':'Help and enquiries','إعدادات البورصة العراقية':'Iraqi Exchange Settings','إدارة حسابك وتفضيلات التطبيق':'Manage your account and app preferences',
    'اختيار اللغة':'App language','العربية':'Arabic','الإنجليزية':'English','الكردية':'Kurdish','الفارسية':'Persian',
    'منصة لمتابعة العملات والأسواق والذهب.':'A platform for tracking currency rates, local markets and gold prices.',
    'المؤسس والمطور: ضرغام وتوت':'Founder and Developer: Dhargham Watout',
    'تتيح لك البورصة العراقية متابعة أسعار العملات العالمية مقابل الدينار العراقي، والاطلاع على أسعار السوق المحلي في المدن العراقية، ومتابعة أسعار الذهب وحساب قيمته. كما توفر محولاً للعملات ودليلاً للصيرفات ومحلات الذهب ومنافذ توزيع الرواتب، مع إمكانية استخدام المفضلة والإشعارات لمتابعة ما يهمك.':'Iraqi Exchange helps you follow world currency rates against the Iraqi dinar, check local market prices across Iraqi cities, track gold prices and calculate gold value. It also provides a currency converter and a directory of exchange offices, gold shops and salary distribution outlets, with favourites and notifications to help you follow what matters to you.',
    'السوق المحلي العراقي':'Iraqi Local Market','أسعار السوق العراقي':'Iraqi Market Prices','متابعة أسعار بيع الدولار في المدن العراقية':'Track US dollar selling prices in Iraqi cities',
    'السعر لكل 100 دولار أمريكي':'Price per 100 US dollars','تحديث الأسعار':'Refresh prices','إعادة المحاولة':'Try again',
    'لا توجد أسعار متاحة حالياً.':'No prices are currently available.','مصدر الأسعار':'Price Source','زيارة مصدر البيانات':'Visit data source',
    'آخر تحديث: ':'Last update: ','تحديث بيانات المصدر: ':'Source data updated: ','د.ع':'IQD','غير متوفر':'Unavailable',
    'تعذر الاتصال بمصدر أسعار السوق. تحقق من الإنترنت وحاول مجدداً.':'Could not connect to the market price source. Check your internet connection and try again.',
    'تعذر فتح رابط المصدر':'Could not open the source link','وقت التحديث غير متوفر':'Update time unavailable',
    'الأسعار إرشادية وقد تختلف عن أسعار الصيرفات الفعلية. الأسعار القديمة موضحة بتنبيه.':'Prices are indicative and may differ from actual exchange office prices. Older prices are marked with an alert.',
    'سعر البيع لكل 100 دولار':'Selling price per 100 dollars','أسعار المدن':'City prices',
    'دليل المنشآت':'Business Directory',
    'حساب البورصة العراقية':'Iraqi Exchange Account',
    'حسابي':'My Account',
  },
  'fa': {
    'إشعارات الحساب':'اعلان‌های حساب','معلومات ومساعدة':'اطلاعات و راهنما','معلومات البورصة العراقية':'اطلاعات بورس عراق',
    'دليل المنشآت':'راهنمای مراکز کسب‌وکار',
    'حساب البورصة العراقية':'حساب بورس عراق',
    'حسابي':'حساب من',
  },
  'ku': {
    'دليل المنشآت':'ڕێنمایی دامەزراوەکان',
    'حساب البورصة العراقية':'هەژماری بۆرسەی عێراق',
    'حسابي':'هەژمارەکەم',
  },
};

String tx(BuildContext context, String value) {
  final language = Localizations.localeOf(context).languageCode;
  return _translations[language]?[value] ?? value;
}
