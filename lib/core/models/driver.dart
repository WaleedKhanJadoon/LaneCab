class Driver {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String profileImageUrl;
  final String vehicleModel;
  final String vehicleNumber;
  final String vehicleColor;
  final double rating;
  final int totalTrips;
  final int reviewCount;
  final bool isOnline;
  final DateTime createdAt;
  final bool isVerified;
  final String bankAccountName;
  final String bankAccountNumber;
  final String bankName;
  final double totalEarnings;
  final double walletBalance;

  Driver({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.profileImageUrl,
    required this.vehicleModel,
    required this.vehicleNumber,
    required this.vehicleColor,
    required this.rating,
    required this.totalTrips,
    required this.reviewCount,
    required this.isOnline,
    required this.createdAt,
    required this.isVerified,
    required this.bankAccountName,
    required this.bankAccountNumber,
    required this.bankName,
    required this.totalEarnings,
    required this.walletBalance,
  });

  factory Driver.fromJson(Map<String, dynamic> json) {
    return Driver(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      email: json['email'] as String? ?? '',
      profileImageUrl: json['profileImageUrl'] as String? ?? '',
      vehicleModel: json['vehicleModel'] as String? ?? '',
      vehicleNumber: json['vehicleNumber'] as String? ?? '',
      vehicleColor: json['vehicleColor'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      totalTrips: json['totalTrips'] as int? ?? 0,
      reviewCount: json['reviewCount'] as int? ?? 0,
      isOnline: json['isOnline'] as bool? ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now()
          : DateTime.now(),
      isVerified: json['isVerified'] as bool? ?? false,
      bankAccountName: json['bankAccountName'] as String? ?? '',
      bankAccountNumber: json['bankAccountNumber'] as String? ?? '',
      bankName: json['bankName'] as String? ?? '',
      totalEarnings: (json['totalEarnings'] as num?)?.toDouble() ?? 0.0,
      walletBalance: (json['walletBalance'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'profileImageUrl': profileImageUrl,
      'vehicleModel': vehicleModel,
      'vehicleNumber': vehicleNumber,
      'vehicleColor': vehicleColor,
      'rating': rating,
      'totalTrips': totalTrips,
      'reviewCount': reviewCount,
      'isOnline': isOnline,
      'createdAt': createdAt.toIso8601String(),
      'isVerified': isVerified,
      'bankAccountName': bankAccountName,
      'bankAccountNumber': bankAccountNumber,
      'bankName': bankName,
      'totalEarnings': totalEarnings,
      'walletBalance': walletBalance,
    };
  }

  Driver copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    String? profileImageUrl,
    String? vehicleModel,
    String? vehicleNumber,
    String? vehicleColor,
    double? rating,
    int? totalTrips,
    int? reviewCount,
    bool? isOnline,
    DateTime? createdAt,
    bool? isVerified,
    String? bankAccountName,
    String? bankAccountNumber,
    String? bankName,
    double? totalEarnings,
    double? walletBalance,
  }) {
    return Driver(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      vehicleModel: vehicleModel ?? this.vehicleModel,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      vehicleColor: vehicleColor ?? this.vehicleColor,
      rating: rating ?? this.rating,
      totalTrips: totalTrips ?? this.totalTrips,
      reviewCount: reviewCount ?? this.reviewCount,
      isOnline: isOnline ?? this.isOnline,
      createdAt: createdAt ?? this.createdAt,
      isVerified: isVerified ?? this.isVerified,
      bankAccountName: bankAccountName ?? this.bankAccountName,
      bankAccountNumber: bankAccountNumber ?? this.bankAccountNumber,
      bankName: bankName ?? this.bankName,
      totalEarnings: totalEarnings ?? this.totalEarnings,
      walletBalance: walletBalance ?? this.walletBalance,
    );
  }
}
