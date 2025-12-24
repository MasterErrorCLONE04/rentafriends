class HostModel {
  final String id;
  final String userId;
  final String name;
  final int age;
  final String city;
  final String description;
  final double pricePerHour;
  final List<String> services;
  final String avatarUrl;
  final List<String> photos;
  final double rating;
  final int reviewCount;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? updatedAt;

  HostModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.age,
    required this.city,
    required this.description,
    required this.pricePerHour,
    required this.services,
    required this.avatarUrl,
    this.photos = const [],
    this.rating = 0.0,
    this.reviewCount = 0,
    this.isActive = true,
    required this.createdAt,
    this.updatedAt,
  });

  factory HostModel.fromJson(Map<String, dynamic> json) {
    return HostModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String,
      age: json['age'] as int,
      city: json['city'] as String,
      description: json['description'] as String,
      pricePerHour: (json['price_per_hour'] as num).toDouble(),
      services: List<String>.from(json['services'] as List),
      avatarUrl: json['avatar_url'] as String,
      photos: json['photos'] != null
          ? List<String>.from(json['photos'] as List)
          : [],
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: json['review_count'] as int? ?? 0,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'age': age,
      'city': city,
      'description': description,
      'price_per_hour': pricePerHour,
      'services': services,
      'avatar_url': avatarUrl,
      'photos': photos,
      'rating': rating,
      'review_count': reviewCount,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  HostModel copyWith({
    String? id,
    String? userId,
    String? name,
    int? age,
    String? city,
    String? description,
    double? pricePerHour,
    List<String>? services,
    String? avatarUrl,
    List<String>? photos,
    double? rating,
    int? reviewCount,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return HostModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      age: age ?? this.age,
      city: city ?? this.city,
      description: description ?? this.description,
      pricePerHour: pricePerHour ?? this.pricePerHour,
      services: services ?? this.services,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      photos: photos ?? this.photos,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
