
import 'package:flutter/material.dart';

class ShopDirectoryScreen extends StatelessWidget {
  final bool isLoggedIn;

  const ShopDirectoryScreen({
    super.key,
    this.isLoggedIn = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('دليل المحلات'),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: isLoggedIn
            ? _buildDirectory()
            : _buildLoginRequired(context),
      ),
    );
  }

  Widget _buildLoginRequired(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.lock_outline,
              size: 75,
              color: Color(0xFFD6AD55),
            ),
            const SizedBox(height: 20),
            const Text(
              'هذا القسم للمستخدمين المسجلين فقط',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Color(0xFF123D30),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'أنشئ حساباً أو سجل دخولك للوصول إلى دليل الصيرفات ومحلات الذهب وأسعارها.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 22),
            ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'سيتم ربط تسجيل الدخول في المرحلة القادمة',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.login),
              label: const Text('تسجيل الدخول'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF16865B),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDirectory() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.storefront_outlined,
              size: 65,
              color: Color(0xFF16865B),
            ),
            SizedBox(height: 16),
            Text(
              'دليل الصيرفات ومحلات الذهب',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Color(0xFF123D30),
              ),
            ),
            SizedBox(height: 10),
            Text(
              'سيتم عرض المحلات المسجلة وأسعارها بعد ربط قاعدة البيانات.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
