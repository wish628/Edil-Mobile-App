class User {
  final String id;
  final String phoneNumber;
  final String? email;
  final String fullName;
  final DateTime? dateOfBirth;
  final String? gender;
  final bool isVerified;
  final bool isActive;
  final DateTime createdAt;

  User({
    required this.id,
    required this.phoneNumber,
    this.email,
    required this.fullName,
    this.dateOfBirth,
    this.gender,
    this.isVerified = false,
    this.isActive = true,
    required this.createdAt,
  });

  // Copy with method for creating updated instances
  User copyWith({
    String? id,
    String? phoneNumber,
    String? email,
    String? fullName,
    DateTime? dateOfBirth,
    String? gender,
    bool? isVerified,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      isVerified: isVerified ?? this.isVerified,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // Convert from JSON
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? json['user_id'] ?? '',
      phoneNumber: json['phoneNumber'] ?? json['phone_number'] ?? '',
      email: json['email'],
      fullName: json['fullName'] ?? json['full_name'] ?? '',
      dateOfBirth: json['dateOfBirth'] != null 
          ? DateTime.tryParse(json['dateOfBirth']) 
          : null,
      gender: json['gender'],
      isVerified: json['isVerified'] ?? json['is_verified'] ?? false,
      isActive: json['isActive'] ?? json['is_active'] ?? true,
      createdAt: DateTime.tryParse(json['createdAt'] ?? json['created_at'] ?? '') ?? DateTime.now(),
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phoneNumber': phoneNumber,
      'email': email,
      'fullName': fullName,
      'dateOfBirth': dateOfBirth?.toIso8601String(),
      'gender': gender,
      'isVerified': isVerified,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}