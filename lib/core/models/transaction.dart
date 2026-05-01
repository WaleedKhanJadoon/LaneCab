enum TransactionType {
  rideEarnings,
  bonus,
  referral,
  withdrawal,
  penalty,
  refund
}

class Transaction {
  final String id;
  final String driverId;
  final TransactionType type;
  final double amount;
  final String description;
  final String? rideId;
  final DateTime timestamp;
  final double balanceBefore;
  final double balanceAfter;
  final String status; // 'pending', 'completed', 'failed'
  final String? referenceId;

  Transaction({
    required this.id,
    required this.driverId,
    required this.type,
    required this.amount,
    required this.description,
    required this.rideId,
    required this.timestamp,
    required this.balanceBefore,
    required this.balanceAfter,
    required this.status,
    required this.referenceId,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as String? ?? '',
      driverId: json['driverId'] as String? ?? '',
      type: TransactionType.values
              .asNameMap()[json['type'] as String? ?? 'rideEarnings'] ??
          TransactionType.rideEarnings,
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      description: json['description'] as String? ?? '',
      rideId: json['rideId'] as String?,
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'] as String) ?? DateTime.now()
          : DateTime.now(),
      balanceBefore: (json['balanceBefore'] as num?)?.toDouble() ?? 0.0,
      balanceAfter: (json['balanceAfter'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? 'completed',
      referenceId: json['referenceId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'driverId': driverId,
      'type': type.name,
      'amount': amount,
      'description': description,
      'rideId': rideId,
      'timestamp': timestamp.toIso8601String(),
      'balanceBefore': balanceBefore,
      'balanceAfter': balanceAfter,
      'status': status,
      'referenceId': referenceId,
    };
  }
}
