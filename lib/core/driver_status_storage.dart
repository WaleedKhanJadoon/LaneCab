import 'package:shared_preferences/shared_preferences.dart';

class DriverStatusStorage {
  static const _kOnline = 'driver_online';

  static Future<void> setOnline(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kOnline, value);
  }

  static Future<bool> isOnline() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kOnline) ?? false; // default OFFLINE
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kOnline);
  }
}
