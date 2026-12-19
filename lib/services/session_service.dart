
import 'package:shared_preferences/shared_preferences.dart';

class SessionService {
  static const String tokenKey = 'auth_token';
  static const String userNameKey = 'user_name';
  static const String userPhoneKey = 'user_phone';
  static const String userRoleKey = 'user_role';

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(tokenKey);
    return token != null && token.trim().isNotEmpty;
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(tokenKey);
  }

  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(userNameKey);
  }

  static Future<String?> getUserPhone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(userPhoneKey);
  }

  static Future<String?> getUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(userRoleKey);
  }

  static Future<void> saveSession({
    required String token,
    String? name,
    String? phone,
    String? role,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(tokenKey, token);

    if (name != null) {
      await prefs.setString(userNameKey, name);
    }

    if (phone != null) {
      await prefs.setString(userPhoneKey, phone);
    }

    if (role != null) {
      await prefs.setString(userRoleKey, role);
    }
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(tokenKey);
    await prefs.remove(userNameKey);
    await prefs.remove(userPhoneKey);
    await prefs.remove(userRoleKey);
  }
}
