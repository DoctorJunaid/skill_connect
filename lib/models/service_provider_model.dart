class ServiceProviderModel {
  final String id;
  final String userId;
  final String category;
  final String description;
  final double hourlyRate;
  final List<String> skills;
  final double latitude;
  final double longitude;
  final String address;
  final bool isAvailable;
  final bool isVerified;
  final double rating;
  final int totalReviews;
  final UserProfile profile;
  final List<ReviewModel> reviews;

  ServiceProviderModel({
    required this.id,
    required this.userId,
    required this.category,
    required this.description,
    required this.hourlyRate,
    required this.skills,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.isAvailable,
    required this.isVerified,
    required this.rating,
    required this.totalReviews,
    required this.profile,
    required this.reviews,
  });

  factory ServiceProviderModel.fromJson(Map<String, dynamic> json) {
    return ServiceProviderModel(
      id: json['id'],
      userId: json['user_id'],
      category: json['category'],
      description: json['description'],
      hourlyRate: json['hourly_rate'].toDouble(),
      skills: List<String>.from(json['skills'] ?? []),
      latitude: json['latitude'].toDouble(),
      longitude: json['longitude'].toDouble(),
      address: json['address'],
      isAvailable: json['is_available'],
      isVerified: json['is_verified'] ?? false,
      rating: json['rating']?.toDouble() ?? 0.0,
      totalReviews: json['total_reviews'] ?? 0,
      profile: UserProfile.fromJson(json['profiles']),
      reviews: (json['reviews'] as List?)
          ?.map((r) => ReviewModel.fromJson(r))
          .toList() ?? [],
    );
  }
}

class UserProfile {
  final String fullName;
  final String? avatarUrl;
  final String phone;

  UserProfile({
    required this.fullName,
    this.avatarUrl,
    required this.phone,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      fullName: json['full_name'],
      avatarUrl: json['avatar_url'],
      phone: json['phone'],
    );
  }
}

class ReviewModel {
  final String id;
  final String customerId;
  final String providerId;
  final double rating;
  final String comment;
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.customerId,
    required this.providerId,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'],
      customerId: json['customer_id'],
      providerId: json['provider_id'],
      rating: json['rating'].toDouble(),
      comment: json['comment'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}