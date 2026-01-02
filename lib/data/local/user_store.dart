import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class UserStore {
  static const _kUserJson = 'user_json';

  Future<void> saveUser(Map<String, dynamic> userJson) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kUserJson, jsonEncode(userJson));
  }

  Future<Map<String, dynamic>?> readUser() async {
    final sp = await SharedPreferences.getInstance();
    final s = sp.getString(_kUserJson);
    if (s == null) return null;
    return jsonDecode(s) as Map<String, dynamic>;
  }

  Future<void> clear() async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove(_kUserJson);
  }
}
