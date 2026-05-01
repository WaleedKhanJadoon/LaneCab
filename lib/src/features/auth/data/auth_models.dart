class DriverSession {
  const DriverSession({
    required this.mobile,
    required this.companyCode,
    required this.driverId,
    required this.countryCode,
    required this.token,
    required this.rememberMe,
    this.lastActiveAt,
  });

  final String mobile;
  final String companyCode;
  final String driverId;
  final String countryCode;
  final String token;
  final bool rememberMe;
  final DateTime? lastActiveAt;

  Map<String, dynamic> toJson() {
    return {
      'mobile': mobile,
      'companyCode': companyCode,
      'driverId': driverId,
      'countryCode': countryCode,
      'token': token,
      'rememberMe': rememberMe,
      'lastActiveAt': lastActiveAt?.toIso8601String(),
    };
  }

  factory DriverSession.fromJson(Map<String, dynamic> json) {
    return DriverSession(
      mobile: (json['mobile'] ?? '') as String,
      companyCode: (json['companyCode'] ?? '') as String,
      driverId: (json['driverId'] ?? '') as String,
      countryCode: (json['countryCode'] ?? 'GB') as String,
      token: (json['token'] ?? '') as String,
      rememberMe: (json['rememberMe'] ?? false) as bool,
      lastActiveAt: json['lastActiveAt'] != null
          ? DateTime.parse(json['lastActiveAt'] as String)
          : null,
    );
  }
}
