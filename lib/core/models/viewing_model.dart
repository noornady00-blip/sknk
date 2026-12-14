class ViewingModel {
  final String id;
  final String propertyId;
  final String propertyTitle;
  final String propertyImage;
  final String ownerId;
  final String ownerName;
  final String studentId;
  final String studentName;
  final String studentPhone;
  final String studentWhatsapp;
  final String? studentUniversity;
  final String? studentFaculty;
  final String? studentIdCardUrl; // كارت/كارنيه الجامعة للطالب (يظهر للأدمن فقط)
  final double bookingPrice; // قيمة السكن/الحجز المطلوب تحويلها
  final String? transferScreenshotUrl; // سكرين شوت تحويل فودافون كاش
  final String vodafoneCashNumber; // رقم فودافون كاش المعتمد (01037864619)
  final bool isEscrowHeld; // هل الفلوس معلقة ومحفوظة لدى سكنك حتى إتمام المعاينة
  final String? refundStatus; // حالة الاسترداد: none / requested / refunded
  final String date;
  final String timeSlot;
  final int attendeesCount;
  final String notes;
  final String status; // 'pending' (قيد مراجعة التحويل), 'accepted' (تم تأكيد الحجز واستلام المبلغ), 'rejected' (مرفوضة), 'refunded' (مستردة مع خصم النسبة), 'completed' (تمت المعاينة والاتفاق)
  final DateTime createdAt;

  String get viewingDate => date;
  String get viewingTime => timeSlot;

  ViewingModel({
    required this.id,
    required this.propertyId,
    required this.propertyTitle,
    this.propertyImage = '',
    required this.ownerId,
    required this.ownerName,
    required this.studentId,
    required this.studentName,
    required this.studentPhone,
    this.studentWhatsapp = '',
    this.studentUniversity,
    this.studentFaculty,
    this.studentIdCardUrl,
    this.bookingPrice = 0.0,
    this.transferScreenshotUrl,
    this.vodafoneCashNumber = '01037864619',
    this.isEscrowHeld = true,
    this.refundStatus = 'none',
    required this.date,
    required this.timeSlot,
    this.attendeesCount = 1,
    this.notes = '',
    this.status = 'pending',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'propertyId': propertyId,
      'propertyTitle': propertyTitle,
      'propertyImage': propertyImage,
      'ownerId': ownerId,
      'ownerName': ownerName,
      'studentId': studentId,
      'studentName': studentName,
      'studentPhone': studentPhone,
      'studentWhatsapp': studentWhatsapp,
      'studentUniversity': studentUniversity,
      'studentFaculty': studentFaculty,
      'studentIdCardUrl': studentIdCardUrl,
      'bookingPrice': bookingPrice,
      'transferScreenshotUrl': transferScreenshotUrl,
      'vodafoneCashNumber': vodafoneCashNumber,
      'isEscrowHeld': isEscrowHeld,
      'refundStatus': refundStatus,
      'date': date,
      'timeSlot': timeSlot,
      'attendeesCount': attendeesCount,
      'notes': notes,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ViewingModel.fromMap(Map<String, dynamic> map, String id) {
    return ViewingModel(
      id: id,
      propertyId: map['propertyId'] ?? '',
      propertyTitle: map['propertyTitle'] ?? '',
      propertyImage: map['propertyImage'] ?? '',
      ownerId: map['ownerId'] ?? '',
      ownerName: map['ownerName'] ?? '',
      studentId: map['studentId'] ?? '',
      studentName: map['studentName'] ?? '',
      studentPhone: map['studentPhone'] ?? '',
      studentWhatsapp: map['studentWhatsapp'] ?? '',
      studentUniversity: map['studentUniversity'],
      studentFaculty: map['studentFaculty'],
      studentIdCardUrl: map['studentIdCardUrl'],
      bookingPrice: (map['bookingPrice'] as num?)?.toDouble() ?? 0.0,
      transferScreenshotUrl: map['transferScreenshotUrl'],
      vodafoneCashNumber: map['vodafoneCashNumber'] ?? '01037864619',
      isEscrowHeld: map['isEscrowHeld'] ?? true,
      refundStatus: map['refundStatus'] ?? 'none',
      date: map['date'] ?? '',
      timeSlot: map['timeSlot'] ?? '',
      attendeesCount: (map['attendeesCount'] as num?)?.toInt() ?? 1,
      notes: map['notes'] ?? '',
      status: map['status'] ?? 'pending',
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt']) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  ViewingModel copyWith({
    String? status,
    String? notes,
    String? date,
    String? timeSlot,
    double? bookingPrice,
    String? transferScreenshotUrl,
    bool? isEscrowHeld,
    String? refundStatus,
  }) {
    return ViewingModel(
      id: id,
      propertyId: propertyId,
      propertyTitle: propertyTitle,
      propertyImage: propertyImage,
      ownerId: ownerId,
      ownerName: ownerName,
      studentId: studentId,
      studentName: studentName,
      studentPhone: studentPhone,
      studentWhatsapp: studentWhatsapp,
      studentUniversity: studentUniversity,
      studentFaculty: studentFaculty,
      studentIdCardUrl: studentIdCardUrl,
      bookingPrice: bookingPrice ?? this.bookingPrice,
      transferScreenshotUrl: transferScreenshotUrl ?? this.transferScreenshotUrl,
      vodafoneCashNumber: vodafoneCashNumber,
      isEscrowHeld: isEscrowHeld ?? this.isEscrowHeld,
      refundStatus: refundStatus ?? this.refundStatus,
      date: date ?? this.date,
      timeSlot: timeSlot ?? this.timeSlot,
      attendeesCount: attendeesCount,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }
}

/// Alias for Housing Booking Model
typedef BookingModel = ViewingModel;


