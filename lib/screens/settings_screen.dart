
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/app_locale.dart';

import 'profile_screen.dart';
import 'login_screen.dart';
import 'about_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const Color darkGreen = Color(0xFF123D30);
  static const Color green = Color(0xFF16865B);
  static const Color gold = Color(0xFFD6AD55);

  bool _priceAlerts = true;
  bool _generalAlerts = true;
  bool _accountAlerts = true;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      _priceAlerts = prefs.getBool('setting_price_alerts') ?? true;
      _generalAlerts = prefs.getBool('setting_general_alerts') ?? true;
      _accountAlerts = prefs.getBool('setting_account_alerts') ?? true;
      _loading = false;
    });
  }

  Future<void> _savePreference(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  void _openPage(Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  void _showPrivacyPolicy() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'سياسة الخصوصية',
          style: TextStyle(
            color: darkGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const SingleChildScrollView(
          child: Text(
            'تحترم البورصة العراقية خصوصية المستخدمين. '
            'تُستخدم بيانات الحساب لتقديم خدمات التطبيق وإدارة '
            'الاشتراكات والإشعارات.\n\n'
            'لا تشارك معلوماتك السرية أو كلمة المرور مع أي شخص. '
            'وعند توفر النسخة المعتمدة من سياسة الخصوصية '
            'سيتم نشر تفاصيل جمع البيانات واستخدامها وحمايتها هنا.',
            style: TextStyle(height: 1.7),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }

  void _showSupport() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'التواصل والدعم الفني',
          style: TextStyle(
            color: darkGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text(
          'نرحب بملاحظاتك واستفساراتك حول تطبيق البورصة العراقية.\n\n'
          'سيتم إضافة قنوات التواصل الرسمية للدعم الفني '
          'في هذا القسم عند اعتمادها.',
          style: TextStyle(height: 1.7),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('حسناً'),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(5, 18, 5, 8),
      child: Text(
        title,
        style: const TextStyle(
          color: green,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _settingsTile({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(13),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: green.withValues(alpha: 0.10),
          child: Icon(icon, color: green),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: darkGreen,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        subtitle: subtitle == null ? null : Text(subtitle),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 15,
          color: Colors.grey,
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _notificationSwitch({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 15),
      activeColor: green,
      title: Text(
        title,
        style: const TextStyle(
          color: darkGreen,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 11),
      ),
      value: value,
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          tx(context, 'الإعدادات'),
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 25),
              children: [
                Container(
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(
                    color: darkGreen,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: gold, width: 1.2),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 25,
                        backgroundColor: Colors.white12,
                        child: Icon(
                          Icons.settings,
                          color: gold,
                          size: 27,
                        ),
                      ),
                      SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tx(context, 'إعدادات البورصة العراقية'),
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              tx(context, 'إدارة حسابك وتفضيلات التطبيق'),
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                Card(
                  elevation: 0,
                  color: Colors.white,
                  child: ValueListenableBuilder<Locale>(
                    valueListenable: AppLocale.notifier,
                    builder: (context, locale, _) => ListTile(
                      leading: const Icon(Icons.language, color: green),
                      title: Text(tx(context, 'اختيار اللغة'), style: const TextStyle(color: darkGreen, fontWeight: FontWeight.w600)),
                      trailing: DropdownButton<String>(
                        value: locale.languageCode,
                        underline: const SizedBox.shrink(),
                        items: [
                          DropdownMenuItem(value: 'ar', child: Text(tx(context, 'العربية'))),
                          DropdownMenuItem(value: 'en', child: Text(tx(context, 'الإنجليزية'))),
                          DropdownMenuItem(value: 'ku', child: Text(tx(context, 'الكردية'))),
                          DropdownMenuItem(value: 'fa', child: Text(tx(context, 'الفارسية'))),
                        ],
                        onChanged: (value) { if (value != null) AppLocale.set(value); },
                      ),
                    ),
                  ),
                ),

                _sectionTitle(tx(context, 'الحساب الشخصي')),

                _settingsTile(
                  icon: Icons.person_outline,
                  title: tx(context, 'الملف الشخصي والحساب'),
                  subtitle: tx(context, 'بيانات الحساب ونوع المستخدم'),
                  onTap: () => _openPage(const ProfileScreen()),
                ),

                _settingsTile(
                  icon: Icons.login,
                  title: tx(context, 'تسجيل الدخول'),
                  subtitle: tx(context, 'الدخول إلى حسابك أو إنشاء حساب'),
                  onTap: () => _openPage(const LoginScreen()),
                ),

                _sectionTitle(tx(context, 'الإشعارات')),

                Card(
                  elevation: 0,
                  color: Colors.white,
                  margin: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Column(
                    children: [
                      _notificationSwitch(
                        title: tx(context, 'تنبيهات الأسعار'),
                        subtitle: tx(context, 'تنبيهات تغير أسعار العملات والمنشآت'),
                        value: _priceAlerts,
                        onChanged: (value) {
                          setState(() => _priceAlerts = value);
                          _savePreference('setting_price_alerts', value);
                        },
                      ),
                      const Divider(height: 1, indent: 15, endIndent: 15),
                      _notificationSwitch(
                        title: tx(context, 'الإشعارات العامة'),
                        subtitle: tx(context, 'الأخبار والتنبيهات العامة'),
                        value: _generalAlerts,
                        onChanged: (value) {
                          setState(() => _generalAlerts = value);
                          _savePreference('setting_general_alerts', value);
                        },
                      ),
                      const Divider(height: 1, indent: 15, endIndent: 15),
                      _notificationSwitch(
                        title: tx(context, 'إشعارات الحساب'),
                        subtitle: tx(context, 'الاشتراكات وحالة الحساب'),
                        value: _accountAlerts,
                        onChanged: (value) {
                          setState(() => _accountAlerts = value);
                          _savePreference('setting_account_alerts', value);
                        },
                      ),
                    ],
                  ),
                ),

                _sectionTitle(tx(context, 'معلومات ومساعدة')),

                _settingsTile(
                  icon: Icons.info_outline,
                  title: tx(context, 'حول التطبيق'),
                  subtitle: tx(context, 'معلومات البورصة العراقية'),
                  onTap: () => _openPage(const AboutScreen()),
                ),

                _settingsTile(
                  icon: Icons.privacy_tip_outlined,
                  title: 'سياسة الخصوصية',
                  onTap: _showPrivacyPolicy,
                ),

                _settingsTile(
                  icon: Icons.support_agent,
                  title: tx(context, 'التواصل والدعم الفني'),
                  subtitle: tx(context, 'المساعدة والاستفسارات'),
                  onTap: _showSupport,
                ),

                const SizedBox(height: 15),

                Center(
                  child: Text(
                    tx(context, 'البورصة العراقية'),
                    style: TextStyle(
                      color: darkGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Center(
                  child: Text(
                    tx(context, 'أسعارك وأسواقك العراقية في مكان واحد'),
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
