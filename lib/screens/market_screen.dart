
import 'package:flutter/material.dart';

class MarketScreen extends StatelessWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('السوق المحلي العراقي'),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF123D30),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'أسعار السوق العراقي',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'متابعة أسعار العملات في السوق المحلي',
                    style: TextStyle(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'الدولار الأمريكي مقابل الدينار العراقي',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Color(0xFF123D30),
              ),
            ),
            const SizedBox(height: 12),
            _infoCard(
              'سعر الشراء',
              'بانتظار بيانات السوق',
              Icons.shopping_cart_outlined,
            ),
            _infoCard(
              'سعر البيع',
              'بانتظار بيانات السوق',
              Icons.sell_outlined,
            ),
            const SizedBox(height: 18),
            const Card(
              color: Colors.white,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Color(0xFFD6AD55),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'ستُعرض الأسعار المحلية بعد ربط مصادر السوق الموثوقة. لن يخترع التطبيق أسعاراً أو يضع أسعاراً من عنده.',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _infoCard(
    String title,
    String value,
    IconData icon,
  ) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF16865B)
              .withValues(alpha: 0.12),
          child: Icon(
            icon,
            color: const Color(0xFF16865B),
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        trailing: Text(
          value,
          style: const TextStyle(
            color: Color(0xFF16865B),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
