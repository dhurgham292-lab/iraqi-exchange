
import 'auth_service.dart';
import 'session_service.dart';

class SessionManager {
  static Future<bool> hasSession() async {
    return SessionService.isLoggedIn();
  }

  static Future<Map<String, dynamic>?> restoreSession() async {
    final loggedIn = await SessionService.isLoggedIn();

    if (!loggedIn) {
      return null;
    }

    try {
      return await AuthService.currentUser();
    } catch (_) {
      await SessionService.clearSession();
      return null;
    }
  }

  static Future<void> logout() async {
    await AuthService.logout();
  }

  static Future<String?> userName() async {
    return SessionService.getUserName();
  }

  static Future<String?> userPhone() async {
    return SessionService.getUserPhone();
  }

  static Future<String?> userRole() async {
    return SessionService.getUserRole();
  }
}
