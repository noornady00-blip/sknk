class ContractModel {
  final String id;
  final String propertyId;
  final String propertyTitle;
  final String ownerId;
  final String ownerName;
  final String studentId;
  final String studentName;
  final double monthlyRent;
  final int durationMonths;
  final DateTime startDate;
  final double commissionRate; // 10%
  final double commissionAmount; // monthlyRent * commissionRate
  final String commissionStatus; // 'pending' (مستحقة), 'under_review' (قيد المراجعة), 'paid' (مدفوعة)
  final String? receiptImage;
  final String notes;
  final DateTime createdAt;

  ContractModel({
    required this.id,
    required this.propertyId,
    required this.propertyTitle,
    required this.ownerId,
    required this.ownerName,
    required this.studentId,
    required this.studentName,
    required this.monthlyRent,
    this.durationMonths = 12,
    DateTime? startDate,
    this.commissionRate = 0.10,
    double? commissionAmount,
    this.commissionStatus = 'pending',
    this.receiptImage,
    this.notes = '',
    DateTime? createdAt,
  })  : startDate = startDate ?? DateTime.now(),
        commissionAmount = commissionAmount ?? (monthlyRent * 0.10),
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'propertyId': propertyId,
      'propertyTitle': propertyTitle,
      'ownerId': ownerId,
      'ownerName': ownerName,
      'studentId': studentId,
      'studentName': studentName,
      'monthlyRent': monthlyRent,
      'durationMonths': durationMonths,
      'startDate': startDate.toIso8601String(),
      'commissionRate': commissionRate,
      'commissionAmount': commissionAmount,
      'commissionStatus': commissionStatus,
      'receiptImage': receiptImage,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ContractModel.fromMap(Map<String, dynamic> map, String id) {
    return ContractModel(
      id: id,
      propertyId: map['propertyId'] ?? '',
      propertyTitle: map['propertyTitle'] ?? '',
      ownerId: map['ownerId'] ?? '',
      ownerName: map['ownerName'] ?? '',
      studentId: map['studentId'] ?? '',
      studentName: map['studentName'] ?? '',
      monthlyRent: (map['monthlyRent'] as num?)?.toDouble() ?? 0.0,
      durationMonths: (map['durationMonths'] as num?)?.toInt() ?? 12,
      startDate: map['startDate'] != null
          ? DateTime.tryParse(map['startDate']) ?? DateTime.now()
          : DateTime.now(),
      commissionRate: (map['commissionRate'] as num?)?.toDouble() ?? 0.10,
      commissionAmount: (map['commissionAmount'] as num?)?.toDouble() ?? 0.0,
      commissionStatus: map['commissionStatus'] ?? 'pending',
      receiptImage: map['receiptImage'],
      notes: map['notes'] ?? '',
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt']) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  ContractModel copyWith({
    String? commissionStatus,
    String? receiptImage,
    String? notes,
  }) {
    return ContractModel(
      id: id,
      propertyId: propertyId,
      propertyTitle: propertyTitle,
      ownerId: ownerId,
      ownerName: ownerName,
      studentId: studentId,
      studentName: studentName,
      monthlyRent: monthlyRent,
      durationMonths: durationMonths,
      startDate: startDate,
      commissionRate: commissionRate,
      commissionAmount: commissionAmount,
      commissionStatus: commissionStatus ?? this.commissionStatus,
      receiptImage: receiptImage ?? this.receiptImage,
      notes: notes ?? this.notes,
      createdAt: createdAt,
    );
  }
}

