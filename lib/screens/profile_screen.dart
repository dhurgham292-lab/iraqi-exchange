
import 'package:flutter/material.dart';
import '../l10n/app_locale.dart';
import '../services/session_manager.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _loggingOut = false;

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل تريد تسجيل الخروج من حسابك؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _loggingOut = true);

    try {
      await SessionManager.logout();

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذر تسجيل الخروج، حاول مرة أخرى'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _loggingOut = false);
      }
    }
  }

  Widget _infoTile({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF16865B)),
      title: Text(title),
      subtitle: Text(value),
    );
  }

  String _roleLabel(String role) {
    switch (role) {
      case 'super_admin':
        return 'المدير العام';
      case 'admin_assistant':
        return 'مساعد المدير';
      case 'business_owner':
        return 'صاحب منشأة';
      default:
        return 'مستخدم';
    }
  }

  @override
  Widget build(BuildContext context) {
    const darkGreen = Color(0xFF123D30);
    const gold = Color(0xFFD6AD55);

    return Scaffold(
      appBar: AppBar(
        title: Text(tx(context, 'حسابي')),
        backgroundColor: darkGreen,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<String?>(
        future: SessionManager.userName(),
        builder: (context, nameSnapshot) {
          return FutureBuilder<String?>(
            future: SessionManager.userPhone(),
            builder: (context, phoneSnapshot) {
              return FutureBuilder<String?>(
                future: SessionManager.userRole(),
                builder: (context, roleSnapshot) {
                  final name = nameSnapshot.data ?? 'مستخدم';
                  final phone = phoneSnapshot.data ?? 'غير متوفر';
                  final role = roleSnapshot.data ?? 'user';

                  return ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      const SizedBox(height: 15),
                      CircleAvatar(
                        radius: 48,
                        backgroundColor: darkGreen,
                        child: const Icon(
                          Icons.person,
                          color: gold,
                          size: 52,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Text(
                        name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: darkGreen,
                        ),
                      ),
                      const SizedBox(height: 25),
                      Card(
                        child: Column(
                          children: [
                            _infoTile(
                              icon: Icons.person_outline,
                              title: 'الاسم',
                              value: name,
                            ),
                            const Divider(height: 1),
                            _infoTile(
                              icon: Icons.phone_outlined,
                              title: 'رقم الهاتف',
                              value: phone,
                            ),
                            const Divider(height: 1),
                            _infoTile(
                              icon: Icons.badge_outlined,
                              title: 'نوع الحساب',
                              value: _roleLabel(role),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),
                      FilledButton.icon(
                        onPressed: _loggingOut ? null : _logout,
                        style: FilledButton.styleFrom(
                          backgroundColor: darkGreen,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                        ),
                        icon: const Icon(Icons.logout),
                        label: Text(
                          _loggingOut
                              ? 'جارٍ تسجيل الخروج...'
                              : 'تسجيل الخروج',
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
