import 'package:shared_preferences/shared_preferences.dart';

class AuthStorage {
  static const _kCompanyCode = "companyCode";
  static const _kPhone = "phone";
  static const _kCountryCode = "countryCode";
  static const _kDriverId = "driverId";
  static const _kIsLoggedIn = "isLoggedIn";

  static Future<void> saveSession({
    required String companyCode,
    required String phone,
    required String countryCode,
    required String driverId,
  }) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kCompanyCode, companyCode);
    await sp.setString(_kPhone, phone);
    await sp.setString(_kCountryCode, countryCode.toUpperCase());
    await sp.setString(_kDriverId, driverId);
    await sp.setBool(_kIsLoggedIn, true);
  }

  static Future<bool> isLoggedIn() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getBool(_kIsLoggedIn) ?? false;
  }

  static Future<String?> getCompanyCode() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString(_kCompanyCode);
  }

  static Future<String?> getPhone() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString(_kPhone);
  }

  static Future<String?> getCountryCode() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString(_kCountryCode);
  }

  static Future<String?> getDriverId() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString(_kDriverId);
  }

  static Future<void> setDriverId(String driverId) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kDriverId, driverId);
  }

  static Future<void> logout() async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove(_kIsLoggedIn);
    await sp.remove(_kCompanyCode);
    await sp.remove(_kPhone);
    await sp.remove(_kCountryCode);
    await sp.remove(_kDriverId);
  }
}
