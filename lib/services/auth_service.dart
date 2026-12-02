import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';

class AuthException implements Exception {
  final String message;
  AuthException(this.message);
  @override
  String toString() => message;
}

class AuthService {
  static const _usersKey = 'users';
  static const _sessionKey = 'session_email';

  // أكواد استرجاع الباسورد بتتخزن مؤقتاً في الميموري
  static final Map<String, String> _resetCodes = {};

  static Future<Map<String, dynamic>> _loadUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_usersKey);
    if (raw == null) return {};
    return Map<String, dynamic>.from(jsonDecode(raw));
  }

  static Future<void> _saveUsers(Map<String, dynamic> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, jsonEncode(users));
  }

  static String _key(String email) => email.trim().toLowerCase();

  static Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final users = await _loadUsers();
    final key = _key(email);
    if (users.containsKey(key)) {
      throw AuthException('This email is already registered');
    }
    users[key] = {'name': name.trim(), 'password': password};
    await _saveUsers(users);
  }

  static Future<String> login({
    required String email,
    required String password,
  }) async {
    final users = await _loadUsers();
    final key = _key(email);
    final user = users[key];
    if (user == null || user['password'] != password) {
      throw AuthException('Incorrect email or password');
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, key);
    return user['name'] as String;
  }

  static Future<Map<String, dynamic>?> currentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_sessionKey);
    if (email == null) return null;
    final users = await _loadUsers();
    final user = users[email];
    if (user == null) return null;
    return {'name': user['name'], 'email': email};
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }

  /// بترجّع الكود (في التطبيق الحقيقي بيتبعت إيميل، هنا هنعرضه في Dialog)
  static Future<String> sendResetCode(String email) async {
    final users = await _loadUsers();
    final key = _key(email);
    if (!users.containsKey(key)) {
      throw AuthException('No account found with this email');
    }
    final code = (100000 + Random().nextInt(900000)).toString();
    _resetCodes[key] = code;
    return code;
  }

  static Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    final key = _key(email);
    if (_resetCodes[key] != code.trim()) {
      throw AuthException('Invalid verification code');
    }
    final users = await _loadUsers();
    users[key]['password'] = newPassword;
    await _saveUsers(users);
    _resetCodes.remove(key);
  }
}