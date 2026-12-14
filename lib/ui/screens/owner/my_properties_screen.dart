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
import '../../widgets/empty_state.dart';
import '../../widgets/role_guard.dart';
import '../../widgets/sknk_smart_image.dart';
import '../student/property_details_screen.dart';
import 'add_property_screen.dart';

class MyPropertiesScreen extends StatefulWidget {
  const MyPropertiesScreen({super.key});

  @override
  State<MyPropertiesScreen> createState() => _MyPropertiesScreenState();
}

class _MyPropertiesScreenState extends State<MyPropertiesScreen> {
  final ImagePicker _picker = ImagePicker();
  String? _uploadingPropertyId;

  Future<void> _confirmDelete(
    BuildContext context,
    PropertyProvider propertyProvider,
    String propertyId,
    String title,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'حذف الوحدة السكنية',
          style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        content: Text(
          'هل أنت متأكد من رغبتك في حذف "$title" نهائياً؟',
          style: GoogleFonts.cairo(fontSize: 13.5, color: AppColors.textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'إلغاء',
              style: GoogleFonts.cairo(color: AppColors.textMuted),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE11D48),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'حذف',
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      await propertyProvider.deleteProperty(propertyId);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تم حذف الوحدة بنجاح', style: GoogleFonts.cairo()),
            backgroundColor: AppColors.dark,
          ),
        );
      }
    }
  }

  Future<void> _uploadPaymentScreenshot({
    required PropertyModel prop,
    required ImageSource source,
    required double feeAmount,
    required double ownerPercent,
    required PropertyProvider propProvider,
  }) async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        imageQuality: 45,
        maxWidth: 720,
      );
      if (picked == null) return;

      if (mounted) {
        setState(() => _uploadingPropertyId = prop.id);
      }

      final screenshotUrl = await ImageCompressionService.processImage(
        file: picked,
        propertyId: 'owner_fee_${prop.id}',
      );

      await propProvider.submitOwnerPaymentAndAutoPublish(
        property: prop,
        screenshotUrl: screenshotUrl,
        feeAmount: feeAmount,
        ownerPercent: ownerPercent,
      );

      if (mounted) {
        setState(() => _uploadingPropertyId = null);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '✅ تم استلام الإسكرين ونشر "${prop.title}" تلقائياً للطلاب!',
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
            ),
            backgroundColor: const Color(0xFF166534),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => _uploadingPropertyId = null);
      }
    }
  }

  void _showUploadedReceipt(PropertyModel prop) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'إسكرين دفع نسبة المنصة',
                    style: GoogleFonts.cairo(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: AppColors.dark,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: prop.ownerTransferScreenshotUrl != null &&
                        prop.ownerTransferScreenshotUrl!.isNotEmpty
                    ? SknkSmartImage(
                        imagePath: prop.ownerTransferScreenshotUrl!,
                        height: 240,
                        width: double.infinity,
                        fit: BoxFit.contain,
                      )
                    : Container(
                        height: 140,
                        color: AppColors.cardSoft,
                        child: Center(
                          child: Text(
                            'لا توجد صورة مرفقة',
                            style: GoogleFonts.cairo(color: AppColors.textMuted),
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final propertyProvider = Provider.of<PropertyProvider>(context);
    final commissionService = Provider.of<CommissionService>(context);
    final user = auth.currentUser;

    final properties = (user != null && !user.isAdmin)
        ? propertyProvider.getPropertiesForOwner(user.uid)
        : propertyProvider.allProperties;

    final totalSpots = properties.fold<int>(0, (sum, p) => sum + p.totalSpots);
    final walletNumber = commissionService.paymentWalletNumber;

    return RoleGuard(
      access: RoleAccess.ownerOnly,
      child: Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'وحداتي السكنية المعروضة',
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
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.lime,
        foregroundColor: AppColors.dark,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddPropertyScreen()),
          );
        },
        icon: const Icon(Icons.add_rounded, size: 22, color: AppColors.dark),
        label: Text(
          'إضافة وحدة',
          style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 13),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.dark,
          onRefresh: () => propertyProvider.refreshForUser(user),
          child: Column(
            children: [
              // Top Real Metrics Row
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    _buildMetricTile(
                      '$totalSpots',
                      'إجمالي الأسرّة',
                      Icons.bed_outlined,
                    ),
                    const SizedBox(width: 8),
                    _buildMetricTile(
                      '${properties.length}',
                      'وحدات مسجلة',
                      Icons.home_outlined,
                    ),
                  ],
                ),
              ),

              // Units List
              Expanded(
                child: properties.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          const SizedBox(height: 60),
                          EmptyStateWidget(
                            title: 'لم تقم بإضافة أي وحدة سكنية بعد',
                            subtitle:
                                'أضف شقتك أو غرفتك الآن لتبدأ في استقبال طلبات السكن من الطلاب',
                            buttonText: '+ إضافة وحدة جديدة',
                            onButtonPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const AddPropertyScreen(),
                                ),
                              );
                            },
                          ),
                        ],
                      )
                    : ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        itemCount: properties.length,
                        itemBuilder: (context, index) {
                          final prop = properties[index];
                          final hasImg = prop.images.isNotEmpty &&
                              prop.images.first.isNotEmpty;
                          final isPending = prop.status == 'pending';
                          final isFreeForOwner =
                              commissionService.isPropertyFreeForOwner(prop) ||
                                  prop.ownerPaymentStatus == 'free';
                          final ownerPct =
                              commissionService.effectiveOwnerPercent(prop);
                          final ownerFee = prop.ownerFeeAmount > 0
                              ? prop.ownerFeeAmount
                              : commissionService.calculateOwnerFee(prop);
                          final isUploadingThis =
                              _uploadingPropertyId == prop.id;

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.cardSoft,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: isPending
                                    ? const Color(0xFFFCD34D)
                                    : AppColors.cardBorder,
                              ),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    // Thumbnail
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: SizedBox(
                                        width: 85,
                                        height: 85,
                                        child: hasImg
                                            ? SknkSmartImage(
                                                imagePath: prop.images.first,
                                                fit: BoxFit.cover,
                                              )
                                            : Container(
                                                color: const Color(0xFFE8E2F8),
                                                child: const Icon(
                                                  Icons.apartment,
                                                  color: Color(0xFF6D28D9),
                                                ),
                                              ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    // Info
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            prop.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.cairo(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                              color: AppColors.dark,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${prop.city} - ${prop.district}',
                                            style: GoogleFonts.cairo(
                                              fontSize: 11.5,
                                              color: AppColors.textMuted,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          SizedBox(
                                            width: double.infinity,
                                            child: Wrap(
                                              alignment:
                                                  WrapAlignment.spaceBetween,
                                              crossAxisAlignment:
                                                  WrapCrossAlignment.center,
                                              spacing: 6,
                                              runSpacing: 4,
                                              children: [
                                                Text(
                                                  '${prop.priceMonthly.toInt()} ج.م / شهر',
                                                  style: GoogleFonts.cairo(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w900,
                                                    color: AppColors.dark,
                                                  ),
                                                ),
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 8,
                                                    vertical: 2,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: isPending
                                                        ? const Color(
                                                            0xFFFEF3C7,
                                                          )
                                                        : AppColors.lime,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      8,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    isPending
                                                        ? 'تحت المراجعة'
                                                        : 'معروض نشط',
                                                    style: GoogleFonts.cairo(
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: isPending
                                                          ? const Color(
                                                              0xFF92400E,
                                                            )
                                                          : AppColors.dark,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 10),

                                // Owner fee / free badge / screenshot upload box right beside apartment!
                                if (isFreeForOwner)
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF0FDF4),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: const Color(0xFFBBF7D0),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            'نسبة المنصة للمالك:',
                                            style: GoogleFonts.cairo(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.bold,
                                              color: const Color(0xFF166534),
                                            ),
                                          ),
                                        ),
                                        Row(
                                          children: [
                                            Text(
                                              '${ownerPct.toInt()}%',
                                              style: GoogleFonts.cairo(
                                                fontSize: 11.5,
                                                color: AppColors.textMuted,
                                                decoration:
                                                    TextDecoration.lineThrough,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: AppColors.lime,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                'رفع مجاناً',
                                                style: GoogleFonts.cairo(
                                                  fontSize: 10.5,
                                                  fontWeight: FontWeight.w900,
                                                  color: AppColors.dark,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  )
                                else if (isPending)
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFFBEB),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: const Color(0xFFFDE68A),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                'الشقة تحت المراجعة',
                                                style: GoogleFonts.cairo(
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w900,
                                                  color:
                                                      const Color(0xFF92400E),
                                                ),
                                              ),
                                            ),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                '${ownerFee.toInt()} ج.م (${ownerPct.toInt()}%)',
                                                style: GoogleFonts.cairo(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w900,
                                                  color: AppColors.dark,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'يرجى دفع نسبة المنصة على هذا الرقم ثم إرسال إسكرين التحويل هنا ليتم نشرها تلقائياً:',
                                          style: GoogleFonts.cairo(
                                            fontSize: 11,
                                            color: const Color(0xFF78350F),
                                            height: 1.45,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            border: Border.all(
                                              color: const Color(0xFFFDE68A),
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  alignment:
                                                      AlignmentDirectional
                                                          .centerStart,
                                                  child: Text(
                                                    walletNumber,
                                                    style: GoogleFonts.cairo(
                                                      fontSize: 14.5,
                                                      fontWeight:
                                                          FontWeight.w900,
                                                      letterSpacing: 1.1,
                                                      color: AppColors.dark,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              InkWell(
                                                onTap: () {
                                                  Clipboard.setData(
                                                    ClipboardData(
                                                      text: walletNumber,
                                                    ),
                                                  );
                                                  ScaffoldMessenger.of(context)
                                                      .showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        'تم نسخ الرقم $walletNumber',
                                                        style:
                                                            GoogleFonts.cairo(),
                                                      ),
                                                      backgroundColor:
                                                          AppColors.dark,
                                                    ),
                                                  );
                                                },
                                                child: Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 10,
                                                    vertical: 4,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: AppColors.dark,
                                                    borderRadius:
                                                        BorderRadius.circular(8),
                                                  ),
                                                  child: Text(
                                                    'نسخ الرقم',
                                                    style: GoogleFonts.cairo(
                                                      fontSize: 10.5,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        if (isUploadingThis)
                                          const Center(
                                            child: Padding(
                                              padding: EdgeInsets.symmetric(
                                                vertical: 6,
                                              ),
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: AppColors.dark,
                                              ),
                                            ),
                                          )
                                        else
                                          Row(
                                            children: [
                                              Expanded(
                                                child: ElevatedButton(
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        AppColors.lime,
                                                    foregroundColor:
                                                        AppColors.dark,
                                                    elevation: 0,
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 10,
                                                      vertical: 8,
                                                    ),
                                                    shape:
                                                        RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        10,
                                                      ),
                                                    ),
                                                  ),
                                                  onPressed: () =>
                                                      _uploadPaymentScreenshot(
                                                    prop: prop,
                                                    source: ImageSource.gallery,
                                                    feeAmount: ownerFee,
                                                    ownerPercent: ownerPct,
                                                    propProvider:
                                                        propertyProvider,
                                                  ),
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      const Icon(
                                                        Icons
                                                            .upload_file_rounded,
                                                        size: 16,
                                                      ),
                                                      const SizedBox(width: 6),
                                                      Flexible(
                                                        child: Text(
                                                          'إرسال الإسكرين (نشر تلقائي)',
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style:
                                                              GoogleFonts.cairo(
                                                            fontSize: 11,
                                                            fontWeight:
                                                                FontWeight.w900,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              OutlinedButton(
                                                style: OutlinedButton.styleFrom(
                                                  backgroundColor: Colors.white,
                                                  foregroundColor:
                                                      AppColors.dark,
                                                  side: const BorderSide(
                                                    color: AppColors.cardBorder,
                                                  ),
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 10,
                                                    vertical: 8,
                                                  ),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      10,
                                                    ),
                                                  ),
                                                ),
                                                onPressed: () =>
                                                    _uploadPaymentScreenshot(
                                                  prop: prop,
                                                  source: ImageSource.camera,
                                                  feeAmount: ownerFee,
                                                  ownerPercent: ownerPct,
                                                  propProvider:
                                                      propertyProvider,
                                                ),
                                                child: const Icon(
                                                  Icons.camera_alt_outlined,
                                                  size: 16,
                                                ),
                                              ),
                                            ],
                                          ),
                                      ],
                                    ),
                                  )
                                else
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppColors.cardBorder,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'نسبة المنصة (${ownerPct.toInt()}% = ${ownerFee.toInt()} ج.م)',
                                                style: GoogleFonts.cairo(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.bold,
                                                  color: AppColors.dark,
                                                ),
                                              ),
                                              Text(
                                                (prop.ownerTransferScreenshotUrl ??
                                                            '')
                                                        .isNotEmpty
                                                    ? 'تم السداد والنشر بنجاح ✔'
                                                    : 'منشورة ومتاحة للطلاب ✔',
                                                style: GoogleFonts.cairo(
                                                  fontSize: 10.5,
                                                  fontWeight: FontWeight.w700,
                                                  color:
                                                      const Color(0xFF166534),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if ((prop.ownerTransferScreenshotUrl ??
                                                '')
                                            .isNotEmpty) ...[
                                          const SizedBox(width: 8),
                                          InkWell(
                                            onTap: () =>
                                                _showUploadedReceipt(prop),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 5,
                                              ),
                                              decoration: BoxDecoration(
                                                color:
                                                    const Color(0xFFDCFCE7),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                'عرض الإسكرين',
                                                style: GoogleFonts.cairo(
                                                  fontSize: 10.5,
                                                  fontWeight: FontWeight.bold,
                                                  color:
                                                      const Color(0xFF166534),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),

                                const Divider(
                                  height: 16,
                                  color: AppColors.cardBorder,
                                ),
                                SizedBox(
                                  width: double.infinity,
                                  child: Wrap(
                                    alignment: WrapAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    spacing: 4,
                                    runSpacing: 4,
                                    children: [
                                      TextButton.icon(
                                        style: TextButton.styleFrom(
                                          foregroundColor: const Color(
                                            0xFFE11D48,
                                          ),
                                        ),
                                        onPressed: () => _confirmDelete(
                                          context,
                                          propertyProvider,
                                          prop.id,
                                          prop.title,
                                        ),
                                        icon: const Icon(
                                          Icons.delete_outline_rounded,
                                          size: 16,
                                        ),
                                        label: Text(
                                          'حذف الوحدة',
                                          style: GoogleFonts.cairo(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      TextButton.icon(
                                        style: TextButton.styleFrom(
                                          foregroundColor: AppColors.dark,
                                        ),
                                        onPressed: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  PropertyDetailsScreen(
                                                property: prop,
                                              ),
                                            ),
                                          );
                                        },
                                        icon: const Icon(
                                          Icons.remove_red_eye_outlined,
                                          size: 16,
                                        ),
                                        label: Text(
                                          'معاينة كما يراها الطالب',
                                          style: GoogleFonts.cairo(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildMetricTile(String value, String label, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.cardSoft,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: AppColors.dark),
            const SizedBox(height: 4),
            Text(
              value,
              style: GoogleFonts.cairo(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: AppColors.dark,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.cairo(
                fontSize: 10,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
