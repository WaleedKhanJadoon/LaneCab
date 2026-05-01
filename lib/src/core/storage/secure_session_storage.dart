import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureSessionStorage {
  static const _storage = FlutterSecureStorage();
  static const _sessionKey = 'driver_session';

  Future<void> save(Map<String, dynamic> payload) async {
    await _storage.write(key: _sessionKey, value: jsonEncode(payload));
  }

  Future<Map<String, dynamic>?> read() async {
    final value = await _storage.read(key: _sessionKey);
    if (value == null || value.isEmpty) return null;
    return jsonDecode(value) as Map<String, dynamic>;
  }

  Future<void> clear() async {
    await _storage.delete(key: _sessionKey);
  }
}
