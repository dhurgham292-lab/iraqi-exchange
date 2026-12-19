
import 'package:flutter/material.dart';

import '../services/session_manager.dart';
import '../screens/login_screen.dart';

class AuthGuard extends StatefulWidget {
  final Widget child;

  const AuthGuard({
    super.key,
    required this.child,
  });

  @override
  State<AuthGuard> createState() => _AuthGuardState();
}

class _AuthGuardState extends State<AuthGuard> {
  late Future<bool> _sessionCheck;

  @override
  void initState() {
    super.initState();
    _sessionCheck = SessionManager.hasSession();
  }

  void _retry() {
    setState(() {
      _sessionCheck = SessionManager.hasSession();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _sessionCheck,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                color: Color(0xFF16865B),
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('تعذر التحقق من تسجيل الدخول'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _retry,
                    child: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            ),
          );
        }

        if (snapshot.data == true) {
          return widget.child;
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF1F7F3),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.lock_outline,
                    size: 65,
                    color: Color(0xFF123D30),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'دليل الصيرفات والصاغة',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF123D30),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'هذا القسم متاح للمستخدمين المسجلين فقط. '
                    'يرجى تسجيل الدخول للمتابعة.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF123D30),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                      ),
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(),
                          ),
                        );

                        if (mounted) {
                          _retry();
                        }
                      },
                      child: const Text('تسجيل الدخول'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
