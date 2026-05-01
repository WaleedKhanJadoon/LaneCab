import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:url_launcher/url_launcher.dart';

import '../domain/dispatcher_contact.dart';
import '../domain/call_log.dart';

class CallService {
  final FlutterSecureStorage secureStorage;

  static const String _callLogsKey = 'call_logs';

  CallService({required this.secureStorage});

  static const DispatcherContact _defaultDispatcher = DispatcherContact(
    name: 'Dispatch Control',
    phoneNumber: '+18005550199',
    extension: '204',
    officeHours: '24/7 operations',
    email: 'dispatch@lanecab.app',
    region: 'Central Dispatch',
  );

  /// Get all call logs
  Future<List<CallLog>> getCallLogs() async {
    final json = await secureStorage.read(key: _callLogsKey);
    if (json == null) return [];

    final List<dynamic> decoded = jsonDecode(json) as List<dynamic>;
    return decoded
        .map((e) => CallLog.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Add a call log
  Future<void> addCallLog({
    required String passengerName,
    required String phoneNumber,
    required Duration duration,
    required String direction, // 'incoming' or 'outgoing'
  }) async {
    final logs = await getCallLogs();
    final newLog = CallLog(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      passengerName: passengerName,
      phoneNumber: phoneNumber,
      callTime: DateTime.now(),
      duration: duration,
      direction: direction,
    );
    logs.add(newLog);
    await _saveCallLogs(logs);
  }

  DispatcherContact getDispatcherContact({String? companyCode}) {
    if (companyCode == null || companyCode.trim().isEmpty) {
      return _defaultDispatcher;
    }

    return DispatcherContact(
      name: '${companyCode.toUpperCase()} Dispatch',
      phoneNumber: _defaultDispatcher.phoneNumber,
      extension: _defaultDispatcher.extension,
      officeHours: _defaultDispatcher.officeHours,
      email: 'dispatch.${companyCode.toLowerCase()}@lanecab.app',
      region: '${companyCode.toUpperCase()} Operations Desk',
    );
  }

  Future<bool> placeCall({
    required String contactName,
    required String phoneNumber,
    String direction = 'outgoing',
  }) async {
    final uri = Uri.parse('tel:$phoneNumber');
    if (!await canLaunchUrl(uri)) {
      return false;
    }

    await launchUrl(uri);
    await addCallLog(
      passengerName: contactName,
      phoneNumber: phoneNumber,
      duration: const Duration(seconds: 0),
      direction: direction,
    );
    return true;
  }

  Future<void> logIncomingDispatcherCall({
    required String phoneNumber,
    Duration duration = const Duration(seconds: 0),
  }) async {
    await addCallLog(
      passengerName: 'Dispatcher',
      phoneNumber: phoneNumber,
      duration: duration,
      direction: 'incoming',
    );
  }

  /// Clear call log history
  Future<void> clearCallLogs() async {
    await secureStorage.delete(key: _callLogsKey);
  }

  /// Get recent calls (limit 20)
  Future<List<CallLog>> getRecentCalls({int limit = 20}) async {
    final logs = await getCallLogs();
    logs.sort((a, b) => b.callTime.compareTo(a.callTime));
    return logs.take(limit).toList();
  }

  /// Get calls with a specific contact
  Future<List<CallLog>> getCallsWith(String phoneNumber) async {
    final logs = await getCallLogs();
    return logs.where((log) => log.phoneNumber == phoneNumber).toList();
  }

  Future<void> _saveCallLogs(List<CallLog> logs) async {
    final json = jsonEncode(logs.map((e) => e.toJson()).toList());
    await secureStorage.write(key: _callLogsKey, value: json);
  }
}

