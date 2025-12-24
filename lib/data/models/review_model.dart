class ReviewModel {
  final String id;
  final String bookingId;
  final String clientId;
  final String hostId;
  final int rating; // 1-5
  final String? comment;
  final DateTime createdAt;

  // Datos adicionales para UI
  final String? clientName;
  final String? clientAvatarUrl;

  ReviewModel({
    required this.id,
    required this.bookingId,
    required this.clientId,
    required this.hostId,
    required this.rating,
    this.comment,
    required this.createdAt,
    this.clientName,
    this.clientAvatarUrl,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'] as String,
      bookingId: json['booking_id'] as String,
      clientId: json['client_id'] as String,
      hostId: json['host_id'] as String,
      rating: json['rating'] as int,
      comment: json['comment'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      clientName: json['client_name'] as String?,
      clientAvatarUrl: json['client_avatar_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'booking_id': bookingId,
      'client_id': clientId,
      'host_id': hostId,
      'rating': rating,
      'comment': comment,
      'created_at': createdAt.toIso8601String(),
    };
  }

  ReviewModel copyWith({
    String? id,
    String? bookingId,
    String? clientId,
    String? hostId,
    int? rating,
    String? comment,
    DateTime? createdAt,
    String? clientName,
    String? clientAvatarUrl,
  }) {
    return ReviewModel(
      id: id ?? this.id,
      bookingId: bookingId ?? this.bookingId,
      clientId: clientId ?? this.clientId,
      hostId: hostId ?? this.hostId,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      createdAt: createdAt ?? this.createdAt,
      clientName: clientName ?? this.clientName,
      clientAvatarUrl: clientAvatarUrl ?? this.clientAvatarUrl,
    );
  }
}

