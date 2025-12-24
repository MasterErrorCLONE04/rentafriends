import 'message_model.dart';

class ChatModel {
  final String id;
  final String clientId;
  final String hostId;
  final String? bookingId;
  final DateTime createdAt;

  // Datos adicionales para UI
  final String? clientName;
  final String? clientAvatarUrl;
  final String? hostName;
  final String? hostAvatarUrl;
  final MessageModel? lastMessage;
  final int unreadCount;

  ChatModel({
    required this.id,
    required this.clientId,
    required this.hostId,
    this.bookingId,
    required this.createdAt,
    this.clientName,
    this.clientAvatarUrl,
    this.hostName,
    this.hostAvatarUrl,
    this.lastMessage,
    this.unreadCount = 0,
  });

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    return ChatModel(
      id: json['id'] as String,
      clientId: json['client_id'] as String,
      hostId: json['host_id'] as String,
      bookingId: json['booking_id'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      clientName: json['client_name'] as String?,
      clientAvatarUrl: json['client_avatar_url'] as String?,
      hostName: json['host_name'] as String?,
      hostAvatarUrl: json['host_avatar_url'] as String?,
      lastMessage: json['last_message'] != null
          ? MessageModel.fromJson(json['last_message'] as Map<String, dynamic>)
          : null,
      unreadCount: json['unread_count'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'client_id': clientId,
      'host_id': hostId,
      'booking_id': bookingId,
      'created_at': createdAt.toIso8601String(),
    };
  }

  ChatModel copyWith({
    String? id,
    String? clientId,
    String? hostId,
    String? bookingId,
    DateTime? createdAt,
    String? clientName,
    String? clientAvatarUrl,
    String? hostName,
    String? hostAvatarUrl,
    MessageModel? lastMessage,
    int? unreadCount,
  }) {
    return ChatModel(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      hostId: hostId ?? this.hostId,
      bookingId: bookingId ?? this.bookingId,
      createdAt: createdAt ?? this.createdAt,
      clientName: clientName ?? this.clientName,
      clientAvatarUrl: clientAvatarUrl ?? this.clientAvatarUrl,
      hostName: hostName ?? this.hostName,
      hostAvatarUrl: hostAvatarUrl ?? this.hostAvatarUrl,
      lastMessage: lastMessage ?? this.lastMessage,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}

