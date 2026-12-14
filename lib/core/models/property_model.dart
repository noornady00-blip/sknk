class PropertyModel {
  final String id;
  final String ownerId;
  final String ownerName;
  final String ownerPhone;
  final String ownerWhatsapp;
  final double ownerRating;
  final bool isOwnerVerified;

  final String title;
  final String description;
  final String housingType; // 'شقة', 'غرفة', 'استوديو'
  final double priceMonthly;
  final double deposit;

  // Per-apartment platform percentages & payment tracking
  final double? ownerCommissionPercent;
  final double? studentCommissionPercent;
  final bool isOwnerFeeFree;
  final bool isStudentFeeFree;
  final String ownerPaymentStatus; // 'pending_payment' | 'paid' | 'free'
  final double ownerFeeAmount;
  final String? ownerTransferScreenshotUrl;
  final String? ownerFeePaidAt;

  final String governorate;
  final String city;
  final String district;
  final String nearestUniversity;
  final String distanceToUniversity;

  final int bedrooms;
  final int bathrooms;
  final int totalSpots;
  final int availableSpots;
  final int floor;
  final bool hasElevator;
  final String furnishingStatus; // 'مفروش بالكامل', 'نصف مفروش', 'غير مفروش'

  final List<String> amenities;
  final List<String> images;
  final List<String> rules;

  final String status; // 'active', 'pending', 'rented'
  final double rating;
  final int reviewCount;
  final int viewsCount;
  final DateTime createdAt;

  PropertyModel({
    required this.id,
    required this.ownerId,
    required this.ownerName,
    required this.ownerPhone,
    required this.ownerWhatsapp,
    this.ownerRating = 4.8,
    this.isOwnerVerified = true,
    required this.title,
    required this.description,
    required this.housingType,
    required this.priceMonthly,
    this.deposit = 0.0,
    this.ownerCommissionPercent,
    this.studentCommissionPercent,
    this.isOwnerFeeFree = false,
    this.isStudentFeeFree = false,
    this.ownerPaymentStatus = 'paid',
    this.ownerFeeAmount = 0.0,
    this.ownerTransferScreenshotUrl,
    this.ownerFeePaidAt,
    required this.governorate,
    required this.city,
    required this.district,
    required this.nearestUniversity,
    this.distanceToUniversity = '500 متر من الجامعة (5 دقائق مشيًا)',
    this.bedrooms = 2,
    this.bathrooms = 1,
    this.totalSpots = 4,
    this.availableSpots = 2,
    this.floor = 3,
    this.hasElevator = true,
    this.furnishingStatus = 'مفروش بالكامل',
    this.amenities = const ['واي فاي', 'مطبخ', 'تكييف', 'غسالة', 'أمن'],
    this.images = const [],
    this.rules = const ['طلاب فقط', 'ممنوع التدخين'],
    this.status = 'active',
    this.rating = 4.8,
    this.reviewCount = 24,
    this.viewsCount = 120,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  PropertyModel copyWith({
    String? title,
    String? description,
    String? housingType,
    double? priceMonthly,
    double? deposit,
    double? ownerCommissionPercent,
    bool clearOwnerCommissionPercent = false,
    double? studentCommissionPercent,
    bool clearStudentCommissionPercent = false,
    bool? isOwnerFeeFree,
    bool? isStudentFeeFree,
    String? ownerPaymentStatus,
    double? ownerFeeAmount,
    String? ownerTransferScreenshotUrl,
    bool clearOwnerTransferScreenshot = false,
    String? ownerFeePaidAt,
    String? status,
  }) {
    return PropertyModel(
      id: id,
      ownerId: ownerId,
      ownerName: ownerName,
      ownerPhone: ownerPhone,
      ownerWhatsapp: ownerWhatsapp,
      ownerRating: ownerRating,
      isOwnerVerified: isOwnerVerified,
      title: title ?? this.title,
      description: description ?? this.description,
      housingType: housingType ?? this.housingType,
      priceMonthly: priceMonthly ?? this.priceMonthly,
      deposit: deposit ?? this.deposit,
      ownerCommissionPercent: clearOwnerCommissionPercent
          ? null
          : (ownerCommissionPercent ?? this.ownerCommissionPercent),
      studentCommissionPercent: clearStudentCommissionPercent
          ? null
          : (studentCommissionPercent ?? this.studentCommissionPercent),
      isOwnerFeeFree: isOwnerFeeFree ?? this.isOwnerFeeFree,
      isStudentFeeFree: isStudentFeeFree ?? this.isStudentFeeFree,
      ownerPaymentStatus: ownerPaymentStatus ?? this.ownerPaymentStatus,
      ownerFeeAmount: ownerFeeAmount ?? this.ownerFeeAmount,
      ownerTransferScreenshotUrl: clearOwnerTransferScreenshot
          ? null
          : (ownerTransferScreenshotUrl ?? this.ownerTransferScreenshotUrl),
      ownerFeePaidAt: ownerFeePaidAt ?? this.ownerFeePaidAt,
      governorate: governorate,
      city: city,
      district: district,
      nearestUniversity: nearestUniversity,
      distanceToUniversity: distanceToUniversity,
      bedrooms: bedrooms,
      bathrooms: bathrooms,
      totalSpots: totalSpots,
      availableSpots: availableSpots,
      floor: floor,
      hasElevator: hasElevator,
      furnishingStatus: furnishingStatus,
      amenities: amenities,
      images: images,
      rules: rules,
      status: status ?? this.status,
      rating: rating,
      reviewCount: reviewCount,
      viewsCount: viewsCount,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ownerId': ownerId,
      'ownerName': ownerName,
      'ownerPhone': ownerPhone,
      'ownerWhatsapp': ownerWhatsapp,
      'ownerRating': ownerRating,
      'isOwnerVerified': isOwnerVerified,
      'title': title,
      'description': description,
      'housingType': housingType,
      'priceMonthly': priceMonthly,
      'deposit': deposit,
      'ownerCommissionPercent': ownerCommissionPercent,
      'studentCommissionPercent': studentCommissionPercent,
      'isOwnerFeeFree': isOwnerFeeFree,
      'isStudentFeeFree': isStudentFeeFree,
      'ownerPaymentStatus': ownerPaymentStatus,
      'ownerFeeAmount': ownerFeeAmount,
      'ownerTransferScreenshotUrl': ownerTransferScreenshotUrl,
      'ownerFeePaidAt': ownerFeePaidAt,
      'governorate': governorate,
      'city': city,
      'district': district,
      'nearestUniversity': nearestUniversity,
      'distanceToUniversity': distanceToUniversity,
      'bedrooms': bedrooms,
      'bathrooms': bathrooms,
      'totalSpots': totalSpots,
      'availableSpots': availableSpots,
      'floor': floor,
      'hasElevator': hasElevator,
      'furnishingStatus': furnishingStatus,
      'amenities': amenities,
      'images': images,
      'rules': rules,
      'status': status,
      'rating': rating,
      'reviewCount': reviewCount,
      'viewsCount': viewsCount,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory PropertyModel.fromMap(Map<String, dynamic> map, String id) {
    final parsedStatus = map['status'] ?? 'active';
    return PropertyModel(
      id: id,
      ownerId: map['ownerId'] ?? '',
      ownerName: map['ownerName'] ?? 'مالك الوحدة',
      ownerPhone: map['ownerPhone'] ?? '',
      ownerWhatsapp: map['ownerWhatsapp'] ?? '',
      ownerRating: (map['ownerRating'] as num?)?.toDouble() ?? 4.8,
      isOwnerVerified: map['isOwnerVerified'] ?? true,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      housingType: map['housingType'] ?? 'شقة',
      priceMonthly: (map['priceMonthly'] as num?)?.toDouble() ?? 0.0,
      deposit: (map['deposit'] as num?)?.toDouble() ?? 0.0,
      ownerCommissionPercent:
          (map['ownerCommissionPercent'] as num?)?.toDouble(),
      studentCommissionPercent:
          (map['studentCommissionPercent'] as num?)?.toDouble(),
      isOwnerFeeFree: map['isOwnerFeeFree'] ?? false,
      isStudentFeeFree: map['isStudentFeeFree'] ?? false,
      ownerPaymentStatus: map['ownerPaymentStatus'] ??
          (parsedStatus == 'pending' ? 'pending_payment' : 'paid'),
      ownerFeeAmount: (map['ownerFeeAmount'] as num?)?.toDouble() ?? 0.0,
      ownerTransferScreenshotUrl:
          map['ownerTransferScreenshotUrl']?.toString(),
      ownerFeePaidAt: map['ownerFeePaidAt']?.toString(),
      governorate: map['governorate'] ?? '',
      city: map['city'] ?? '',
      district: map['district'] ?? '',
      nearestUniversity: map['nearestUniversity'] ?? '',
      distanceToUniversity: map['distanceToUniversity'] ?? 'قريب من الجامعة',
      bedrooms: (map['bedrooms'] as num?)?.toInt() ?? 1,
      bathrooms: (map['bathrooms'] as num?)?.toInt() ?? 1,
      totalSpots: (map['totalSpots'] as num?)?.toInt() ?? 1,
      availableSpots: (map['availableSpots'] as num?)?.toInt() ?? 1,
      floor: (map['floor'] as num?)?.toInt() ?? 1,
      hasElevator: map['hasElevator'] ?? false,
      furnishingStatus: map['furnishingStatus'] ?? 'مفروش بالكامل',
      amenities: List<String>.from(map['amenities'] ?? []),
      images: (map['images'] as List?)
              ?.map((e) => e.toString())
              .map((img) {
                if (img.contains('file_000000007c748210865321fa1ba2afc8') ||
                    img.contains('file_0000000095dc8210b737c51a7719cfa5') ||
                    img.contains('logo.jpg')) {
                  return 'assets/images/room_cozy.jpg';
                }
                return img;
              })
              .toList() ??
          [],
      rules: List<String>.from(map['rules'] ?? []),
      status: parsedStatus,
      rating: (map['rating'] as num?)?.toDouble() ?? 4.8,
      reviewCount: (map['reviewCount'] as num?)?.toInt() ?? 0,
      viewsCount: (map['viewsCount'] as num?)?.toInt() ?? 0,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt']) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
