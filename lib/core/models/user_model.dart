class UserModel {
  final String uid;
  final String email;
  final String name;
  final String phoneNumber;
  final String whatsappNumber;
  final String? role; // 'student' or 'owner'
  final bool profileCompleted;
  final DateTime createdAt;

  // Student specific fields
  final String? governorate;
  final String? center;
  final String? university;
  final String? faculty;
  final String? studentIdCardUrl; // صورة كارنيه الجامعة (تظهر للأدمن فقط)

  // Owner specific fields
  final String? ownerType; // 'مالك أصلي' / 'مفوض بالإدارة'
  final String? profileImageUrl;
  final String? city;
  final bool isVerified;

  UserModel({
    required this.uid,
    required this.email,
    required this.name,
    this.phoneNumber = '',
    this.whatsappNumber = '',
    this.role,
    this.profileCompleted = false,
    DateTime? createdAt,
    this.governorate,
    this.center,
    this.university,
    this.faculty,
    this.studentIdCardUrl,
    this.ownerType,
    this.profileImageUrl,
    this.city,
    this.isVerified = false,
  }) : createdAt = createdAt ?? DateTime.now();

  bool get isStudent => role == 'student';
  bool get isOwner => role == 'owner';
  static const String superAdminEmail = 'noornady00@gmail.com';
  bool get isAdmin => role == 'admin' || email.toLowerCase().trim() == superAdminEmail;

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'phoneNumber': phoneNumber,
      'whatsappNumber': whatsappNumber,
      'role': role,
      'profileCompleted': profileCompleted,
      'createdAt': createdAt.toIso8601String(),
      'governorate': governorate,
      'center': center,
      'university': university,
      'faculty': faculty,
      'studentIdCardUrl': studentIdCardUrl,
      'ownerType': ownerType,
      'profileImageUrl': profileImageUrl,
      'city': city,
      'isVerified': isVerified,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      whatsappNumber: map['whatsappNumber'] ?? '',
      role: map['role'],
      profileCompleted: map['profileCompleted'] ?? false,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt']) ?? DateTime.now()
          : DateTime.now(),
      governorate: map['governorate'],
      center: map['center'],
      university: map['university'],
      faculty: map['faculty'],
      studentIdCardUrl: map['studentIdCardUrl'],
      ownerType: map['ownerType'],
      profileImageUrl: map['profileImageUrl'],
      city: map['city'],
      isVerified: map['isVerified'] ?? false,
    );
  }

  UserModel copyWith({
    String? name,
    String? phoneNumber,
    String? whatsappNumber,
    String? role,
    bool? profileCompleted,
    String? governorate,
    String? center,
    String? university,
    String? faculty,
    String? studentIdCardUrl,
    String? ownerType,
    String? profileImageUrl,
    String? city,
    bool? isVerified,
  }) {
    return UserModel(
      uid: uid,
      email: email,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      role: role ?? this.role,
      profileCompleted: profileCompleted ?? this.profileCompleted,
      createdAt: createdAt,
      governorate: governorate ?? this.governorate,
      center: center ?? this.center,
      university: university ?? this.university,
      faculty: faculty ?? this.faculty,
      studentIdCardUrl: studentIdCardUrl ?? this.studentIdCardUrl,
      ownerType: ownerType ?? this.ownerType,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      city: city ?? this.city,
      isVerified: isVerified ?? this.isVerified,
    );
  }
}

