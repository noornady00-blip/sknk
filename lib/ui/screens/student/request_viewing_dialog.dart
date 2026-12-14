import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/models/property_model.dart';
import '../../../core/models/viewing_model.dart';
import '../../../core/services/commission_service.dart';
import '../../../core/services/image_compression_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/viewing_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/role_guard.dart';
import '../../widgets/sknk_smart_image.dart';
import 'student_bookings_screen.dart';

class BookingHousingScreen extends StatefulWidget {
  final PropertyModel property;

  const BookingHousingScreen({super.key, required this.property});

  @override
  State<BookingHousingScreen> createState() => _BookingHousingScreenState();
}

class _BookingHousingScreenState extends State<BookingHousingScreen> {
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _senderPhoneController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  String? _transferScreenshotUrl;
  String? _localIdCardUrl;
  String? _validationError;
  bool _isProcessingScreenshot = false;
  bool _isProcessingCard = false;
  bool _isSubmitting = false;

  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  String _selectedTimeSlot = '2:00 م - 4:00 م';

  final List<String> _timeSlots = [
    '10:00 ص - 12:00 م',
    '12:00 م - 2:00 م',
    '2:00 م - 4:00 م',
    '4:00 م - 6:00 م',
    '6:00 م - 8:00 م',
  ];

  static const String _defaultVodafoneCashNumber = '01037864619';

  @override
  void dispose() {
    _notesController.dispose();
    _senderPhoneController.dispose();
    super.dispose();
  }

  void _copyVodafoneNumber(String walletNumber) {
    Clipboard.setData(ClipboardData(text: walletNumber));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'تم نسخ رقم فودافون كاش ($walletNumber) بنجاح ✅',
          style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.dark,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _pickScreenshot(ImageSource source) async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: source,
        imageQuality: 55,
        maxWidth: 800,
      );
      if (photo == null) return;

      setState(() {
        _isProcessingScreenshot = true;
        _validationError = null;
      });

      final processedUrl = await ImageCompressionService.processImage(
        file: photo,
        propertyId: 'vodafone_transfers',
      );

      if (mounted) {
        setState(() {
          _transferScreenshotUrl = processedUrl;
          _isProcessingScreenshot = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isProcessingScreenshot = false);
      }
    }
  }

  Future<void> _pickIdCard(ImageSource source) async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: source,
        imageQuality: 55,
        maxWidth: 800,
      );
      if (photo == null) return;

      setState(() {
        _isProcessingCard = true;
        _validationError = null;
      });

      final processedUrl = await ImageCompressionService.processImage(
        file: photo,
        propertyId: 'student_cards',
      );

      if (mounted) {
        setState(() {
          _localIdCardUrl = processedUrl;
          _isProcessingCard = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isProcessingCard = false);
      }
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.dark,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppColors.dark,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _submitBooking() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final viewingProvider = Provider.of<ViewingProvider>(
      context,
      listen: false,
    );
    final user = auth.currentUser;

    final commissionService =
        Provider.of<CommissionService?>(context, listen: false);
    final studentPct =
        commissionService?.effectiveStudentPercent(widget.property) ??
            (widget.property.studentCommissionPercent ??
                CommissionService.defaultStudentPercent);
    final isStudentFree =
        commissionService?.isPropertyFreeForStudent(widget.property) ??
            widget.property.isStudentFeeFree;
    final depositAmount = isStudentFree
        ? 0.0
        : CommissionService.computeAmount(
            widget.property.priceMonthly,
            studentPct,
          );
    final walletNumber =
        commissionService?.paymentWalletNumber ?? _defaultVodafoneCashNumber;

    if (!isStudentFree &&
        depositAmount > 0 &&
        (_transferScreenshotUrl == null || _transferScreenshotUrl!.isEmpty)) {
      setState(() {
        _validationError =
            '⚠️ يرجى إرفاق صورة إشعار تحويل فودافون كاش لتأكيد الحجز.';
      });
      return;
    }

    if (user == null || (!user.isStudent && !user.isAdmin)) {
      setState(() {
        _validationError =
            '⚠️ يرجى تسجيل الدخول بحساب طالب لإرسال طلب الحجز ومتابعته.';
      });
      return;
    }

    final idCard = user.studentIdCardUrl ?? _localIdCardUrl;
    if (idCard == null || idCard.isEmpty) {
      setState(() {
        _validationError =
            '⚠️ يرجى إرفاق صورة كارنيه الكلية أو بطاقة الرقم القومي للتحقق.';
      });
      return;
    }

    setState(() {
      _validationError = null;
      _isSubmitting = true;
    });

    final booking = ViewingModel(
      id: 'book_${DateTime.now().millisecondsSinceEpoch}',
      propertyId: widget.property.id,
      propertyTitle: widget.property.title,
      propertyImage: widget.property.images.isNotEmpty
          ? widget.property.images.first
          : '',
      ownerId: widget.property.ownerId,
      ownerName: widget.property.ownerName,
      studentId: user.uid,
      studentName: user.name.isNotEmpty ? user.name : 'طالب سكنك',
      studentPhone: _senderPhoneController.text.trim().isNotEmpty
          ? _senderPhoneController.text.trim()
          : (user.phoneNumber.isNotEmpty
                ? user.phoneNumber
                : '01012345678'),
      studentWhatsapp: user.whatsappNumber,
      studentUniversity: user.university ?? 'جامعة المنيا',
      studentFaculty: user.faculty ?? 'عام',
      studentIdCardUrl: idCard,
      bookingPrice: depositAmount,
      transferScreenshotUrl: isStudentFree ? null : _transferScreenshotUrl,
      vodafoneCashNumber: walletNumber,
      isEscrowHeld: depositAmount > 0,
      refundStatus: 'none',
      date: '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
      timeSlot: _selectedTimeSlot,
      attendeesCount: 1,
      notes: _notesController.text.trim(),
      status: 'pending',
    );

    try {
      await viewingProvider.requestViewing(booking);
    } catch (_) {}

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    // Show Success Dialog
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                color: Color(0xFFDCFCE7),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Color(0xFF166534),
                size: 36,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'تم استلام طلب المعاينة بنجاح!',
              style: GoogleFonts.cairo(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'يتم الآن مراجعة إشعار التحويل وتأكيد الموعد معك ومع المالك. يمكنك متابعة حالة الطلب في صفحة الحجوزات.',
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 12,
                color: AppColors.textMuted,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            CustomButton(
              text: 'الذهاب إلى حجوزاتي',
              onPressed: () {
                Navigator.of(dialogCtx).pop();
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (_) => const StudentBookingsScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.currentUser;
    final commissionService = Provider.of<CommissionService?>(context);
    final studentPct =
        commissionService?.effectiveStudentPercent(widget.property) ??
            (widget.property.studentCommissionPercent ??
                CommissionService.defaultStudentPercent);
    final isStudentFree =
        commissionService?.isPropertyFreeForStudent(widget.property) ??
            widget.property.isStudentFeeFree;
    final depositAmount = isStudentFree
        ? 0.0
        : CommissionService.computeAmount(
            widget.property.priceMonthly,
            studentPct,
          );
    final walletNumber =
        commissionService?.paymentWalletNumber ?? _defaultVodafoneCashNumber;

    return RoleGuard(
      access: RoleAccess.studentOrGuest,
      child: Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_forward_ios,
            color: AppColors.dark,
            size: 18,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'حجز السكن وسداد العربون',
          style: GoogleFonts.cairo(
            fontWeight: FontWeight.bold,
            color: AppColors.dark,
            fontSize: 16,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Property mini preview card (Match 14-booking-request.png)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.cardSoft,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        width: 70,
                        height: 70,
                        child: widget.property.images.isNotEmpty
                            ? SknkSmartImage(
                                imagePath: widget.property.images.first,
                                fit: BoxFit.cover,
                              )
                            : Container(
                                color: const Color(0xFFE8E2F8),
                                child: const Icon(
                                  Icons.home,
                                  color: Color(0xFF6D28D9),
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.property.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.cairo(
                              fontWeight: FontWeight.bold,
                              fontSize: 13.5,
                              color: AppColors.dark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${widget.property.city} - ${widget.property.district}',
                            style: GoogleFonts.cairo(
                              fontSize: 11,
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${widget.property.priceMonthly.toInt()} ج.م / شهرياً',
                            style: GoogleFonts.cairo(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: AppColors.dark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Lilac Escrow Guarantee Notice
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.lavenderNotice,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFD8CCF1)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.shield_outlined,
                      color: Color(0xFF7C3AED),
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'عربون الحجز يضمن جديتك ويحفظ حقك. يظل المبلغ محفوظاً لدى المنصة حتى إتمام المعاينة وموافقتك التامة، ومسترد بالكامل في حال عدم التراضي.',
                        style: GoogleFonts.cairo(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF4C1D95),
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Vodafone Cash / Free Deposit Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isStudentFree
                      ? const Color(0xFFF0FDF4)
                      : AppColors.cardSoft,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isStudentFree
                        ? const Color(0xFFBBF7D0)
                        : AppColors.cardBorder,
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'مبلغ العربون (${studentPct.toInt()}%):',
                          style: GoogleFonts.cairo(
                            fontSize: 13,
                            color: AppColors.textMuted,
                          ),
                        ),
                        if (isStudentFree)
                          Row(
                            children: [
                              Text(
                                '${studentPct.toInt()}%',
                                style: GoogleFonts.cairo(
                                  fontSize: 13,
                                  color: AppColors.textMuted,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.lime,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'رفع مجاناً (0 ج.م)',
                                  style: GoogleFonts.cairo(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.dark,
                                  ),
                                ),
                              ),
                            ],
                          )
                        else
                          Text(
                            '${depositAmount.toInt()} ج.م',
                            style: GoogleFonts.cairo(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: AppColors.dark,
                            ),
                          ),
                      ],
                    ),
                    if (!isStudentFree && depositAmount > 0) ...[
                      const Divider(height: 20, color: AppColors.cardBorder),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              color: Color(0xFFE60000),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.phone_android,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'محفظة فودافون كاش المنصة',
                                  style: GoogleFonts.cairo(
                                    fontSize: 11.5,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                                Text(
                                  walletNumber,
                                  style: GoogleFonts.cairo(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.2,
                                    color: AppColors.dark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.dark,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () => _copyVodafoneNumber(walletNumber),
                            icon: const Icon(Icons.copy, size: 14),
                            label: Text(
                              'نسخ',
                              style: GoogleFonts.cairo(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      const SizedBox(height: 8),
                      Text(
                        'تم تحديد هذه الشقة مجاناً من الإدارة — لا يلزم تحويل عربون أو إرسال إسكرين، يمكنك إرسال طلب المعاينة مباشرة.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.cairo(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF166534),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),

              if (!isStudentFree && depositAmount > 0) ...[
                // Upload Transfer Screenshot Box
                Text(
                  'إشعار التحويل (سكرين شوت المحفظة) *',
                  style: GoogleFonts.cairo(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.dark,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.cardSoft,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _transferScreenshotUrl != null
                          ? const Color(0xFF166534)
                          : AppColors.cardBorder,
                    ),
                  ),
                  child: Column(
                    children: [
                      if (_transferScreenshotUrl != null) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            height: 140,
                            width: double.infinity,
                            child: SknkSmartImage(
                              imagePath: _transferScreenshotUrl!,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.check_circle,
                              color: Color(0xFF166534),
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'تم إرفاق إشعار التحويل بنجاح',
                              style: GoogleFonts.cairo(
                                color: const Color(0xFF166534),
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ] else ...[
                        const Icon(
                          Icons.cloud_upload_outlined,
                          size: 32,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'ارفع لقطة شاشة لرسالة نجاح تحويل فودافون كاش',
                          style: GoogleFonts.cairo(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      if (_isProcessingScreenshot)
                        const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.dark,
                        )
                      else
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  side: const BorderSide(
                                    color: AppColors.cardBorder,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: () =>
                                    _pickScreenshot(ImageSource.gallery),
                                child: Text(
                                  _transferScreenshotUrl != null
                                      ? 'تغيير من المعرض'
                                      : 'من المعرض',
                                  style: GoogleFonts.cairo(
                                    fontSize: 12,
                                    color: AppColors.dark,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  side: const BorderSide(
                                    color: AppColors.cardBorder,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: () =>
                                    _pickScreenshot(ImageSource.camera),
                                child: Text(
                                  'التقاط صورة',
                                  style: GoogleFonts.cairo(
                                    fontSize: 12,
                                    color: AppColors.dark,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Student ID Card Check
              if (user?.studentIdCardUrl == null &&
                  _localIdCardUrl == null) ...[
                Text(
                  'صورة كارنيه الكلية أو بطاقة الرقم القومي *',
                  style: GoogleFonts.cairo(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.dark,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.cardSoft,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.badge_outlined,
                        color: AppColors.dark,
                        size: 24,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'مطلوب للتحقق من هويتك كطالب',
                          style: GoogleFonts.cairo(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                      if (_isProcessingCard)
                        const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.dark,
                          ),
                        )
                      else
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            side: const BorderSide(color: AppColors.cardBorder),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () => _pickIdCard(ImageSource.gallery),
                          child: Text(
                            'رفع الكارنيه',
                            style: GoogleFonts.cairo(
                              fontSize: 12,
                              color: AppColors.dark,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Viewing Date & Time
              Text(
                'موعد المعاينة المقترح',
                style: GoogleFonts.cairo(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.dark,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: _selectDate,
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.cardSoft,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_month_outlined,
                              size: 16,
                              color: AppColors.dark,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                              style: GoogleFonts.cairo(
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                                color: AppColors.dark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _timeSlots.map((slot) {
                    final isSelected = _selectedTimeSlot == slot;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedTimeSlot = slot),
                      child: Container(
                        margin: const EdgeInsets.only(left: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.dark : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.dark
                                : AppColors.cardBorder,
                          ),
                        ),
                        child: Text(
                          slot,
                          style: GoogleFonts.cairo(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : AppColors.dark,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),

              // Sender Phone number (optional)
              CustomTextField(
                controller: _senderPhoneController,
                labelText:
                    'رقم المحفظة التي قمت بالتحويل منها (اختياري للتحقق)',
                hintText: 'مثال: 010xxxxxxxx',
                keyboardType: TextInputType.phone,
                prefixIcon: Icons.phone_android,
              ),
              const SizedBox(height: 14),

              // Notes field
              CustomTextField(
                controller: _notesController,
                labelText: 'ملاحظات إضافية للمالك أو المنصة',
                hintText:
                    'مثال: أود معاينة الغرفة والتأكد من توفر مكتب دراسي...',
                maxLines: 2,
              ),
              const SizedBox(height: 16),

              // Validation Error message if any
              if (_validationError != null) ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE4E6),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _validationError!,
                    style: GoogleFonts.cairo(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF9F1239),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // Submit Button
              CustomButton(
                text: 'إرسال طلب الحجز للمراجعة',
                isLoading: _isSubmitting,
                onPressed: _submitBooking,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
