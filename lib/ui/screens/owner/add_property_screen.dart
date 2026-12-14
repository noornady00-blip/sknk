import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/models/property_model.dart';
import '../../../core/services/commission_service.dart';
import '../../../core/services/image_compression_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/property_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/role_guard.dart';

class AddPropertyScreen extends StatefulWidget {
  const AddPropertyScreen({super.key});

  @override
  State<AddPropertyScreen> createState() => _AddPropertyScreenState();
}

class _AddPropertyScreenState extends State<AddPropertyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  final _distanceController = TextEditingController();
  final _customAmenityController = TextEditingController();
  final _customDistrictController = TextEditingController();

  String _housingType = 'شقة كاملة';
  final String _selectedGovernorate = 'المنيا';
  String _selectedDistrict = 'دماريس';
  String _selectedUniversity = 'جامعة المنيا';

  int _bedrooms = 3;
  int _bathrooms = 2;
  int _spots = 4;

  final List<String> _housingTypes = [
    'شقة كاملة',
    'غرفة مفردة',
    'سرير بسكن مشترك',
    'استوديو',
  ];

  final List<String> _districts = [
    'دماريس',
    'شلبي',
    'عزبة شاهين',
    'الإخصاص',
    'طه حسين',
    'المنيا الجديدة',
    'أبو هلال',
    'مكان آخر',
  ];

  final List<String> _universities = [
    'جامعة المنيا',
    'جامعة دراية',
    'جامعة المنيا الأهلية',
    'جامعة اللوتس',
  ];

  final List<String> _amenitiesOptions = [
    'واي فاي',
    'تكييف',
    'مطبخ مجهز',
    'غسالة',
    'مصعد',
    'أمن وحراسة',
    'بلكونة',
    'مكتب دراسي',
  ];
  final List<String> _selectedAmenities = [
    'واي فاي',
    'مطبخ مجهز',
    'تكييف',
    'غسالة',
  ];

  final ImagePicker _picker = ImagePicker();
  final List<XFile> _selectedImages = [];
  bool _isSubmitting = false;

  Future<void> _pickImagesFromGallery() async {
    try {
      final List<XFile> picked = await _picker.pickMultiImage(
        imageQuality: 65,
        maxWidth: 960,
      );
      if (picked.isNotEmpty) {
        setState(() => _selectedImages.addAll(picked));
      }
    } catch (_) {}
  }

  Future<void> _pickImageFromCamera() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 65,
        maxWidth: 960,
      );
      if (photo != null) {
        setState(() => _selectedImages.add(photo));
      }
    } catch (_) {}
  }

  void _removeImage(int index) {
    setState(() => _selectedImages.removeAt(index));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _distanceController.dispose();
    _customAmenityController.dispose();
    _customDistrictController.dispose();
    super.dispose();
  }

  void _addCustomAmenity() {
    final text = _customAmenityController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      if (!_amenitiesOptions.contains(text)) {
        _amenitiesOptions.add(text);
      }
      if (!_selectedAmenities.contains(text)) {
        _selectedAmenities.add(text);
      }
      _customAmenityController.clear();
    });
  }

  Future<void> _submitProperty() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final propProvider = Provider.of<PropertyProvider>(context, listen: false);
    final commissionService =
        Provider.of<CommissionService?>(context, listen: false);
    final user = auth.currentUser;
    if (user == null || (!user.isOwner && !user.isAdmin)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'إضافة الوحدات السكنية متاحة لحسابات الملاك فقط.',
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final monthlyPrice =
        double.tryParse(_priceController.text.trim()) ?? 1500.0;
    final ownerPercent = commissionService?.ownerCommissionPercent ??
        CommissionService.defaultOwnerPercent;
    final isOwnerFree = commissionService?.isOwnerFree ?? false;
    final ownerFee = isOwnerFree
        ? 0.0
        : CommissionService.computeAmount(monthlyPrice, ownerPercent);
    final walletNumber = commissionService?.paymentWalletNumber ??
        CommissionService.defaultWalletNumber;

    setState(() => _isSubmitting = true);
    final propId = 'prop_${DateTime.now().millisecondsSinceEpoch}';

    final List<String> processedImages = [];
    if (_selectedImages.isNotEmpty) {
      for (final file in _selectedImages) {
        final imgData = await ImageCompressionService.processImage(
          file: file,
          propertyId: propId,
        );
        processedImages.add(imgData);
      }
    } else {
      processedImages.add('assets/images/room_cozy.jpg');
    }

    final resolvedDistrict = _selectedDistrict == 'مكان آخر'
        ? _customDistrictController.text.trim()
        : _selectedDistrict;

    final newProp = PropertyModel(
      id: propId,
      ownerId: user.uid,
      ownerName: user.name.isNotEmpty ? user.name : 'مالك سكنك',
      ownerPhone: user.phoneNumber.isNotEmpty ? user.phoneNumber : '',
      ownerWhatsapp: user.whatsappNumber.isNotEmpty ? user.whatsappNumber : '',
      ownerRating: 5.0,
      isOwnerVerified: user.isVerified,
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      housingType: _housingType,
      priceMonthly: monthlyPrice,
      deposit: 0.0,
      ownerPaymentStatus: isOwnerFree ? 'free' : 'pending_payment',
      ownerFeeAmount: ownerFee,
      governorate: _selectedGovernorate,
      city: resolvedDistrict,
      district: resolvedDistrict,
      nearestUniversity: _selectedUniversity,
      distanceToUniversity: _distanceController.text.trim().isNotEmpty
          ? _distanceController.text.trim()
          : '350 متر من بوابة الجامعة (4 دقائق مشياً)',
      bedrooms: _bedrooms,
      bathrooms: _bathrooms,
      totalSpots: _spots,
      availableSpots: _spots,
      floor: 2,
      hasElevator: true,
      furnishingStatus: 'مفروش بالكامل',
      amenities: _selectedAmenities,
      images: processedImages,
      rules: ['طلاب فقط', 'الالتزام بنظافة المكان'],
      status: isOwnerFree ? 'active' : 'pending',
    );

    await propProvider.addProperty(newProp);
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (propProvider.lastError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'تعذر حفظ الشقة في قاعدة البيانات، يرجى التأكد من اتصالك وصلاحيات حسابك.',
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (isOwnerFree) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'تم نشر وحدتك السكنية مجاناً بنجاح على منصة سكنك!',
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
          ),
          backgroundColor: const Color(0xFF166534),
        ),
      );
      return;
    }

    // Show "الشقة تحت المراجعة" + payment instructions + optional instant screenshot upload
    await _showReviewAndPayDialog(
      property: newProp,
      ownerPercent: ownerPercent,
      ownerFee: ownerFee,
      walletNumber: walletNumber,
      propProvider: propProvider,
    );
  }

  Future<void> _showReviewAndPayDialog({
    required PropertyModel property,
    required double ownerPercent,
    required double ownerFee,
    required String walletNumber,
    required PropertyProvider propProvider,
  }) async {
    bool isUploadingScreenshot = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          contentPadding: const EdgeInsets.all(20),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: const BoxDecoration(
                    color: Color(0xFFFEF3C7),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.hourglass_top_rounded,
                    color: Color(0xFF92400E),
                    size: 32,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'الشقة تحت المراجعة',
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppColors.dark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'يرجى دفع نسبة المنصة (${ownerFee.toInt()} ج.م — ${ownerPercent.toInt()}% من إيجار الشقة) على الرقم ده:',
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontSize: 12.5,
                  color: AppColors.textMuted,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.cardSoft,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'رقم فودافون كاش المنصة',
                            style: GoogleFonts.cairo(
                              fontSize: 10.5,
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
                          horizontal: 10,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: walletNumber));
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'تم نسخ الرقم $walletNumber',
                              style: GoogleFonts.cairo(),
                            ),
                            backgroundColor: AppColors.dark,
                          ),
                        );
                      },
                      icon: const Icon(Icons.copy, size: 14),
                      label: Text(
                        'نسخ',
                        style: GoogleFonts.cairo(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.lavenderNotice,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFD8CCF1)),
                ),
                child: Text(
                  'أرسل إسكرين التحويل هنا الآن أو في الخانة الموجودة بجانب الشقة في «وحداتي» وسيتم نشرها تلقائياً.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.cairo(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF4C1D95),
                    height: 1.45,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (isUploadingScreenshot)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: CircularProgressIndicator(color: AppColors.dark),
                  ),
                )
              else ...[
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.lime,
                    foregroundColor: AppColors.dark,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () async {
                    try {
                      final XFile? picked = await _picker.pickImage(
                        source: ImageSource.gallery,
                        imageQuality: 45,
                        maxWidth: 720,
                      );
                      if (picked == null) return;
                      setModalState(() => isUploadingScreenshot = true);

                      final screenshotUrl =
                          await ImageCompressionService.processImage(
                        file: picked,
                        propertyId: 'owner_fee_${property.id}',
                      );

                      await propProvider.submitOwnerPaymentAndAutoPublish(
                        property: property,
                        screenshotUrl: screenshotUrl,
                        feeAmount: ownerFee,
                        ownerPercent: ownerPercent,
                      );

                      if (!mounted) return;
                      if (dialogCtx.mounted) Navigator.of(dialogCtx).pop();
                      Navigator.of(this.context).pop();
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'تم إرسال إسكرين التحويل ونشر الشقة تلقائياً للطلاب!',
                            style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
                          ),
                          backgroundColor: const Color(0xFF166534),
                        ),
                      );
                    } catch (_) {
                      setModalState(() => isUploadingScreenshot = false);
                    }
                  },
                  icon: const Icon(Icons.upload_file_rounded, size: 18),
                  label: Text(
                    'إرسال الإسكرين الآن (نشر تلقائي)',
                    style: GoogleFonts.cairo(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.dark,
                    side: const BorderSide(color: AppColors.cardBorder),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(dialogCtx).pop();
                    Navigator.of(this.context).pop();
                  },
                  child: Text(
                    'إرسال الإسكرين من خانة الشقة في وحداتي',
                    style: GoogleFonts.cairo(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final commissionService = Provider.of<CommissionService?>(context);
    final ownerPercent = commissionService?.ownerCommissionPercent ??
        CommissionService.defaultOwnerPercent;
    final isOwnerFree = commissionService?.isOwnerFree ?? false;
    final walletNumber = commissionService?.paymentWalletNumber ??
        CommissionService.defaultWalletNumber;
    final monthlyPrice =
        double.tryParse(_priceController.text.trim()) ?? 0.0;
    final calculatedFee = isOwnerFree
        ? 0.0
        : CommissionService.computeAmount(monthlyPrice, ownerPercent);

    return RoleGuard(
      access: RoleAccess.ownerOnly,
      child: Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_forward_ios,
            color: AppColors.dark,
            size: 18,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'إضافة وحدة سكنية جديدة',
          style: GoogleFonts.cairo(
            fontWeight: FontWeight.bold,
            color: AppColors.dark,
            fontSize: 17,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Title
                CustomTextField(
                  controller: _titleController,
                  labelText: 'عنوان الإعلان',
                  hintText: 'مثال: شقة طلابية مفروشة قريبة من جامعة المنيا',
                  validator: (v) => v == null || v.isEmpty
                      ? 'يرجى كتابة عنوان الإعلان'
                      : null,
                ),
                const SizedBox(height: 14),

                // Description
                CustomTextField(
                  controller: _descController,
                  labelText: 'وصف تفصيلي للوحدة السكنية',
                  hintText: 'اكتب مواصفات السكن والفرش والمزايا...',
                  maxLines: 3,
                ),
                const SizedBox(height: 18),

                // Housing Type
                Text(
                  'نوع السكن',
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: AppColors.dark,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _housingTypes.map((type) {
                    final isSel = _housingType == type;
                    return GestureDetector(
                      onTap: () => setState(() => _housingType = type),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: isSel ? AppColors.lime : Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isSel
                                ? AppColors.lime
                                : AppColors.cardBorder,
                            width: 1.2,
                          ),
                        ),
                        child: Text(
                          type,
                          style: GoogleFonts.cairo(
                            color: AppColors.dark,
                            fontWeight: isSel
                                ? FontWeight.bold
                                : FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),

                // Monthly Price & Live Owner Fee Notice
                CustomTextField(
                  controller: _priceController,
                  labelText: 'الإيجار الشهري (ج.م)',
                  hintText: 'مثال: 1400',
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  validator: (v) => v == null || v.isEmpty ? 'مطلوب' : null,
                ),
                const SizedBox(height: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: isOwnerFree
                        ? const Color(0xFFF0FDF4)
                        : AppColors.lavenderNotice,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isOwnerFree
                          ? const Color(0xFFBBF7D0)
                          : const Color(0xFFD8CCF1),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                isOwnerFree
                                    ? Icons.verified_rounded
                                    : Icons.percent_rounded,
                                size: 18,
                                color: isOwnerFree
                                    ? const Color(0xFF166534)
                                    : const Color(0xFF7C3AED),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'نسبة المنصة لإضافة الشقة:',
                                style: GoogleFonts.cairo(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: isOwnerFree
                                      ? const Color(0xFF166534)
                                      : const Color(0xFF4C1D95),
                                ),
                              ),
                            ],
                          ),
                          if (isOwnerFree)
                            Row(
                              children: [
                                Text(
                                  '${ownerPercent.toInt()}%',
                                  style: GoogleFonts.cairo(
                                    fontSize: 12,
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
                                    'رفع مجاناً',
                                    style: GoogleFonts.cairo(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.dark,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          else
                            Text(
                              monthlyPrice > 0
                                  ? '${ownerPercent.toInt()}% (${calculatedFee.toInt()} ج.م)'
                                  : '${ownerPercent.toInt()}% من الإيجار',
                              style: GoogleFonts.cairo(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                color: const Color(0xFF4C1D95),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isOwnerFree
                            ? 'تم تحديد إضافة الشقق مجاناً من الإدارة — تُنشر شقتك فوراً بدون أي رسوم.'
                            : 'تُدفع هذه النسبة كعربون إضافة الشقة على رقم $walletNumber بعد رفع البيانات وإرفاق الإسكرين بجانب الشقة لتُنشر تلقائياً.',
                        style: GoogleFonts.cairo(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isOwnerFree
                              ? const Color(0xFF166534)
                              : const Color(0xFF4C1D95),
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // University
                Text(
                  'أقرب جامعة للوحدة',
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: AppColors.dark,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _universities.map((uni) {
                    final isSel = _selectedUniversity == uni;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedUniversity = uni),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: isSel ? AppColors.lime : Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isSel
                                ? AppColors.lime
                                : AppColors.cardBorder,
                            width: 1.2,
                          ),
                        ),
                        child: Text(
                          uni,
                          style: GoogleFonts.cairo(
                            color: AppColors.dark,
                            fontWeight: isSel
                                ? FontWeight.bold
                                : FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),

                // District
                Text(
                  'الحي أو المنطقة',
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: AppColors.dark,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _districts.map((dis) {
                    final isSel = _selectedDistrict == dis;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedDistrict = dis),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: isSel ? AppColors.lime : Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isSel
                                ? AppColors.lime
                                : AppColors.cardBorder,
                            width: 1.2,
                          ),
                        ),
                        child: Text(
                          dis,
                          style: GoogleFonts.cairo(
                            color: AppColors.dark,
                            fontWeight: isSel
                                ? FontWeight.bold
                                : FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                if (_selectedDistrict == 'مكان آخر') ...[
                  const SizedBox(height: 12),
                  CustomTextField(
                    controller: _customDistrictController,
                    labelText: 'اكتب اسم المكان أو المنطقة *',
                    hintText: 'مثال: أرض المولد، حي كدوان...',
                    prefixIcon: Icons.edit_location_alt_outlined,
                    validator: (val) {
                      if (_selectedDistrict == 'مكان آخر' &&
                          (val == null || val.trim().isEmpty)) {
                        return 'يرجى كتابة اسم المكان';
                      }
                      return null;
                    },
                  ),
                ],
                const SizedBox(height: 18),

                // Distance
                CustomTextField(
                  controller: _distanceController,
                  labelText: 'المسافة حتى بوابة الجامعة',
                  hintText:
                      'مثال: 350 متر - 4 دقائق مشياً حتى بوابة جامعة المنيا',
                ),
                const SizedBox(height: 18),

                // Counters (Rooms, Bathrooms, Students)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.cardSoft,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Column(
                    children: [
                      _buildCounterRow(
                        'عدد الغرف',
                        _bedrooms,
                        (v) => setState(() => _bedrooms = v),
                      ),
                      const Divider(height: 16, color: AppColors.cardBorder),
                      _buildCounterRow(
                        'عدد الحمامات',
                        _bathrooms,
                        (v) => setState(() => _bathrooms = v),
                      ),
                      const Divider(height: 16, color: AppColors.cardBorder),
                      _buildCounterRow(
                        'سعة الطلاب',
                        _spots,
                        (v) => setState(() => _spots = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Image Picker Box
                Text(
                  'صور الوحدة السكنية (واقعية وعالية الجودة)',
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: AppColors.dark,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.cardSoft,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Column(
                    children: [
                      if (_selectedImages.isNotEmpty) ...[
                        SizedBox(
                          height: 90,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: _selectedImages.length,
                            itemBuilder: (ctx, i) {
                              return Stack(
                                children: [
                                  Container(
                                    width: 90,
                                    height: 90,
                                    margin: const EdgeInsets.only(left: 8),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      image: DecorationImage(
                                        image: FileImage(
                                          File(_selectedImages[i].path),
                                        ),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 4,
                                    right: 12,
                                    child: GestureDetector(
                                      onTap: () => _removeImage(i),
                                      child: Container(
                                        padding: const EdgeInsets.all(3),
                                        decoration: const BoxDecoration(
                                          color: Colors.red,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.close,
                                          size: 12,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.dark,
                                side: const BorderSide(
                                  color: AppColors.cardBorder,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                              ),
                              onPressed: _pickImagesFromGallery,
                              icon: const Icon(
                                Icons.photo_library_outlined,
                                size: 16,
                              ),
                              label: Text(
                                'من المعرض',
                                style: GoogleFonts.cairo(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.dark,
                                side: const BorderSide(
                                  color: AppColors.cardBorder,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                              ),
                              onPressed: _pickImageFromCamera,
                              icon: const Icon(
                                Icons.camera_alt_outlined,
                                size: 16,
                              ),
                              label: Text(
                                'التقاط صورة',
                                style: GoogleFonts.cairo(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Amenities
                Text(
                  'المميزات والخدمات المتاحة',
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: AppColors.dark,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _amenitiesOptions.map((amenity) {
                    final isSel = _selectedAmenities.contains(amenity);
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (isSel) {
                            _selectedAmenities.remove(amenity);
                          } else {
                            _selectedAmenities.add(amenity);
                          }
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isSel ? AppColors.lime : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSel
                                ? AppColors.lime
                                : AppColors.cardBorder,
                          ),
                        ),
                        child: Text(
                          amenity,
                          style: GoogleFonts.cairo(
                            fontSize: 12,
                            fontWeight: isSel
                                ? FontWeight.bold
                                : FontWeight.w600,
                            color: AppColors.dark,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                // Add custom amenity input (e.g. سخان، ثلاجة، شاشة...)
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: _customAmenityController,
                        labelText: 'إضافة ميزة أو جهاز غير موجود',
                        hintText: 'مثال: سخان، ثلاجة، شاشة...',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Padding(
                      padding: const EdgeInsets.only(top: 22),
                      child: ElevatedButton(
                        onPressed: _addCustomAmenity,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.dark,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          '+ إضافة',
                          style: GoogleFonts.cairo(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // Submit Button
                CustomButton(
                  text: isOwnerFree
                      ? 'رفع ونشر الشقة مجاناً الآن'
                      : 'رفع الشقة والمتابعة لدفع النسبة',
                  isLime: true,
                  isLoading: _isSubmitting,
                  onPressed: _submitProperty,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildCounterRow(
    String label,
    int value,
    ValueChanged<int> onChanged,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.cairo(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: AppColors.dark,
          ),
        ),
        Row(
          children: [
            GestureDetector(
              onTap: () {
                if (value > 1) onChanged(value - 1);
              },
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.remove,
                  size: 16,
                  color: AppColors.dark,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Text(
              '$value',
              style: GoogleFonts.cairo(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(width: 14),
            GestureDetector(
              onTap: () => onChanged(value + 1),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.add, size: 16, color: AppColors.dark),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
