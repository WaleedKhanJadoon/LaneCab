class Rating {
  final String id;
  final String rideId;
  final String fromUserId; // passenger id
  final String toUserId; // driver id
  final double rating;
  final String comment;
  final DateTime ratedAt;
  final List<String> tags; // e.g., 'friendly', 'safe', 'professional', 'clean'

  Rating({
    required this.id,
    required this.rideId,
    required this.fromUserId,
    required this.toUserId,
    required this.rating,
    required this.comment,
    required this.ratedAt,
    required this.tags,
  });

  factory Rating.fromJson(Map<String, dynamic> json) {
    return Rating(
      id: json['id'] as String? ?? '',
      rideId: json['rideId'] as String? ?? '',
      fromUserId: json['fromUserId'] as String? ?? '',
      toUserId: json['toUserId'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      comment: json['comment'] as String? ?? '',
      ratedAt: json['ratedAt'] != null
          ? DateTime.tryParse(json['ratedAt'] as String) ?? DateTime.now()
          : DateTime.now(),
      tags: List<String>.from(json['tags'] as List? ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'rideId': rideId,
      'fromUserId': fromUserId,
      'toUserId': toUserId,
      'rating': rating,
      'comment': comment,
      'ratedAt': ratedAt.toIso8601String(),
      'tags': tags,
    };
  }
}
