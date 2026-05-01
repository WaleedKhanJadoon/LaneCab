class CompanyConfig {
  final String companyCode;
  final bool fareMeterEnabled;
  final int pickupDropoffRadiusMeters;
  final bool schoolRunEnabled;

  // Fare meter settings
  final double fareMeterBaseFare; // in local currency
  final double fareMeterPerKm;
  final double fareMeterPerMinute;
  final double fareMeterMinimum;

  final String dispatcherPhone;

  const CompanyConfig({
    required this.companyCode,
    required this.fareMeterEnabled,
    required this.pickupDropoffRadiusMeters,
    required this.schoolRunEnabled,
    required this.fareMeterBaseFare,
    required this.fareMeterPerKm,
    required this.fareMeterPerMinute,
    required this.fareMeterMinimum,
    required this.dispatcherPhone,
  });

  factory CompanyConfig.fromJson(Map<String, dynamic> json) {
    return CompanyConfig(
      companyCode: (json['companyCode'] as String?) ?? '',
      fareMeterEnabled: (json['fareMeterEnabled'] as bool?) ?? false,
      pickupDropoffRadiusMeters:
          (json['pickupDropoffRadiusMeters'] as num?)?.toInt() ?? 120,
      schoolRunEnabled: (json['schoolRunEnabled'] as bool?) ?? false,
      fareMeterBaseFare:
          (json['fareMeterBaseFare'] as num?)?.toDouble() ?? 40.0,
      fareMeterPerKm: (json['fareMeterPerKm'] as num?)?.toDouble() ?? 12.0,
      fareMeterPerMinute:
          (json['fareMeterPerMinute'] as num?)?.toDouble() ?? 2.0,
      fareMeterMinimum: (json['fareMeterMinimum'] as num?)?.toDouble() ?? 50.0,
      dispatcherPhone: (json['dispatcherPhone'] as String?) ?? '+447000000000',
    );
  }

  Map<String, dynamic> toJson() => {
        'companyCode': companyCode,
        'fareMeterEnabled': fareMeterEnabled,
        'pickupDropoffRadiusMeters': pickupDropoffRadiusMeters,
        'schoolRunEnabled': schoolRunEnabled,
        'fareMeterBaseFare': fareMeterBaseFare,
        'fareMeterPerKm': fareMeterPerKm,
        'fareMeterPerMinute': fareMeterPerMinute,
        'fareMeterMinimum': fareMeterMinimum,
        'dispatcherPhone': dispatcherPhone,
      };
}
