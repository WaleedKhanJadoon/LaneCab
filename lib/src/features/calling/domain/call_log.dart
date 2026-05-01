class CallLog {
  final String id;
  final String passengerName;
  final String phoneNumber;
  final DateTime callTime;
  final Duration duration;
  final String direction; // 'incoming' or 'outgoing'

  CallLog({
    required this.id,
    required this.passengerName,
    required this.phoneNumber,
    required this.callTime,
    required this.duration,
    required this.direction,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'passengerName': passengerName,
        'phoneNumber': phoneNumber,
        'callTime': callTime.toIso8601String(),
        'duration': duration.inSeconds,
        'direction': direction,
      };

  factory CallLog.fromJson(Map<String, dynamic> json) => CallLog(
        id: json['id'] as String,
        passengerName: json['passengerName'] as String,
        phoneNumber: json['phoneNumber'] as String,
        callTime: DateTime.parse(json['callTime'] as String),
        duration: Duration(seconds: json['duration'] as int),
        direction: json['direction'] as String,
      );
}
