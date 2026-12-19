
import 'package:flutter/material.dart';

import 'business_prices_screen.dart';
import 'business_price_history_screen.dart';
import 'business_documents_screen.dart';
import 'business_reviews_screen.dart';
import 'subscription_screen.dart';
import 'price_report_screen.dart';

class BusinessDashboardScreen extends StatelessWidget {
  final String businessId;
  final String businessName;

  const BusinessDashboardScreen({
    super.key,
    required this.businessId,
    required this.businessName,
  });

  static const Color darkGreen = Color(0xFF123D30);
  static const Color green = Color(0xFF16865B);
  static const Color gold = Color(0xFFD6AD55);

  void _openScreen(BuildContext context, Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  Widget _dashboardItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 9,
        ),
        leading: CircleAvatar(
          backgroundColor: green.withOpacity(0.10),
          child: Icon(icon, color: green),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_left),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة المنشأة'),
        backgroundColor: darkGreen,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: darkGreen,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 27,
                  backgroundColor: gold,
                  child: Icon(
                    Icons.store,
                    color: darkGreen,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'مرحباً بك',
                        style: TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        businessName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'خدمات المنشأة',
            style: TextStyle(
              color: darkGreen,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 13),

          _dashboardItem(
            context: context,
            icon: Icons.price_change_outlined,
            title: 'إدارة الأسعار',
            subtitle: 'إضافة الأسعار وتحديثها يدوياً',
            onTap: () => _openScreen(
              context,
              BusinessPricesScreen(businessId: businessId),
            ),
          ),

          _dashboardItem(
            context: context,
            icon: Icons.history,
            title: 'سجل تغييرات الأسعار',
            subtitle: 'متابعة الأسعار السابقة والتغييرات',
            onTap: () => _openScreen(
              context,
              BusinessPriceHistoryScreen(businessId: businessId),
            ),
          ),

          _dashboardItem(
            context: context,
            icon: Icons.folder_outlined,
            title: 'الوثائق والمستندات',
            subtitle: 'رفع ومتابعة وثائق المنشأة',
            onTap: () => _openScreen(
              context,
              BusinessDocumentsScreen(businessId: businessId),
            ),
          ),

          _dashboardItem(
            context: context,
            icon: Icons.star_outline,
            title: 'التقييمات',
            subtitle: 'عرض تقييمات العملاء',
            onTap: () => _openScreen(
              context,
              BusinessReviewsScreen(businessId: businessId),
            ),
          ),

          _dashboardItem(
            context: context,
            icon: Icons.workspace_premium_outlined,
            title: 'الاشتراك والباقات',
            subtitle: 'عرض الباقات وحالة الاشتراك',
            onTap: () => _openScreen(
              context,
              SubscriptionScreen(businessId: businessId),
            ),
          ),

          _dashboardItem(
            context: context,
            icon: Icons.report_problem_outlined,
            title: 'الإبلاغ عن سعر',
            subtitle: 'إرسال بلاغ مع فاتورة أو إيصال',
            onTap: () => _openScreen(
              context,
              PriceReportScreen(businessId: businessId),
            ),
          ),
        ],
      ),
    );
  }
}
