class BookingModel {
  final String id;
  final String clientId;
  final String hostId;
  final DateTime bookingDate;
  final int hours;
  final double totalPrice;
  final String
  status; // 'pending', 'accepted', 'rejected', 'completed', 'cancelled'
  final String? notes;
  final DateTime createdAt;
  final DateTime? updatedAt;

  // Datos adicionales para UI
  final String? hostName;
  final String? hostAvatarUrl;
  final String? clientName;
  final String? clientAvatarUrl;

  BookingModel({
    required this.id,
    required this.clientId,
    required this.hostId,
    required this.bookingDate,
    required this.hours,
    required this.totalPrice,
    required this.status,
    this.notes,
    required this.createdAt,
    this.updatedAt,
    this.hostName,
    this.hostAvatarUrl,
    this.clientName,
    this.clientAvatarUrl,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'] as String,
      clientId: json['client_id'] as String,
      hostId: json['host_id'] as String,
      bookingDate: DateTime.parse(json['booking_date'] as String),
      hours: json['hours'] as int,
      totalPrice: (json['total_price'] as num).toDouble(),
      status: json['status'] as String,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
      hostName: json['host_name'] as String?,
      hostAvatarUrl: json['host_avatar_url'] as String?,
      clientName: json['client_name'] as String?,
      clientAvatarUrl: json['client_avatar_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'client_id': clientId,
      'host_id': hostId,
      'booking_date': bookingDate.toIso8601String(),
      'hours': hours,
      'total_price': totalPrice,
      'status': status,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  BookingModel copyWith({
    String? id,
    String? clientId,
    String? hostId,
    DateTime? bookingDate,
    int? hours,
    double? totalPrice,
    String? status,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? hostName,
    String? hostAvatarUrl,
    String? clientName,
  }) {
    return BookingModel(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      hostId: hostId ?? this.hostId,
      bookingDate: bookingDate ?? this.bookingDate,
      hours: hours ?? this.hours,
      totalPrice: totalPrice ?? this.totalPrice,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      hostName: hostName ?? this.hostName,
      hostAvatarUrl: hostAvatarUrl ?? this.hostAvatarUrl,
      clientName: clientName ?? this.clientName,
      clientAvatarUrl: clientAvatarUrl ?? this.clientAvatarUrl,
    );
  }

  bool get isPending => status == 'pending';
  bool get isAccepted => status == 'accepted';
  bool get isRejected => status == 'rejected';
  bool get isCompleted => status == 'completed';
  bool get isCancelled => status == 'cancelled';
}
