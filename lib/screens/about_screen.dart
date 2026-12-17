
import 'package:flutter/material.dart';

import '../main.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('حول التطبيق'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.trending_up,
                  size: 76,
                  color: IraqiExchangeApp.gold,
                ),
                const SizedBox(height: 20),
                const Text(
                  'البورصة العراقية',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: IraqiExchangeApp.darkGreen,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'منصة لمتابعة العملات والأسواق والذهب.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 32),
                const Divider(),
                const SizedBox(height: 20),
                const Text(
                  'المؤسس والمطور: ضرغام وتوت',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: IraqiExchangeApp.darkGreen,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
