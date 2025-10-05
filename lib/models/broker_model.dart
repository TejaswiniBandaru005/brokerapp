class BrokerModel {
  final String id;
  final String userId;
  final String fullName;
  final String email;
  final String phone;
  final String? profileImage;
  final String? bio;
  final bool identityVerified;
  final double rating;
  final int totalDeals;
  final DateTime createdAt;
  final DateTime updatedAt;

  BrokerModel({
    required this.id,
    required this.userId,
    required this.fullName,
    required this.email,
    required this.phone,
    this.profileImage,
    this.bio,
    this.identityVerified = false,
    this.rating = 0.0,
    this.totalDeals = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BrokerModel.fromJson(Map<String, dynamic> json) {
    return BrokerModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      fullName: json['full_name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      profileImage: json['profile_image'] as String?,
      bio: json['bio'] as String?,
      identityVerified: json['identity_verified'] as bool? ?? false,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      totalDeals: json['total_deals'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'profile_image': profileImage,
      'bio': bio,
      'identity_verified': identityVerified,
      'rating': rating,
      'total_deals': totalDeals,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  BrokerModel copyWith({
    String? id,
    String? userId,
    String? fullName,
    String? email,
    String? phone,
    String? profileImage,
    String? bio,
    bool? identityVerified,
    double? rating,
    int? totalDeals,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BrokerModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      profileImage: profileImage ?? this.profileImage,
      bio: bio ?? this.bio,
      identityVerified: identityVerified ?? this.identityVerified,
      rating: rating ?? this.rating,
      totalDeals: totalDeals ?? this.totalDeals,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
