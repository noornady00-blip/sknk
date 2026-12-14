import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/models/property_model.dart';
import '../../../core/services/commission_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/property_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/role_guard.dart';
import '../../widgets/sknk_smart_image.dart';
import '../../widgets/status_badge.dart';

class AdminPropertiesScreen extends StatefulWidget {
  const AdminPropertiesScreen({super.key});

  @override
  State<AdminPropertiesScreen> createState() => _AdminPropertiesScreenState();
}

class _AdminPropertiesScreenState extends State<AdminPropertiesScreen> {
  String _selectedFilter = 'الكل';
  final List<String> _filters = [
    'الكل',
    'تحت المراجعة',
    'منشورة',
    'مرفوع بإيصال',
    'مجانية',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
      if (RoleRouter.canAccess(user, RoleAccess.adminOnly)) {
        Provider.of<PropertyProvider>(context, listen: false)
            .init(isAdmin: true);
      }
    });
  }

  void _showScreenshotDialog(PropertyModel prop) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'إسكرين تحويل المالك',
                      style: GoogleFonts.cairo(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.dark,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: prop.ownerTransferScreenshotUrl != null &&
                        prop.ownerTransferScreenshotUrl!.isNotEmpty
                    ? SknkSmartImage(
                        imagePath: prop.ownerTransferScreenshotUrl!,
                        height: 260,
                        width: double.infinity,
                        fit: BoxFit.contain,
                      )
                    : Container(
                        height: 150,
                        color: AppColors.cardSoft,
                        child: Center(
                          child: Text(
                            'لم يقم المالك برفع إسكرين بعد',
                            style: GoogleFonts.cairo(color: AppColors.textMuted),
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.cardSoft,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'الوحدة: ${prop.title}',
                      style: GoogleFonts.cairo(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.dark,
                      ),
                    ),
                    Text(
                      'المالك: ${prop.ownerName} (${prop.ownerPhone})',
                      style: GoogleFonts.cairo(
                        fontSize: 11.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                    Text(
                      'نسبة المنصة المسددة: ${prop.ownerFeeAmount.toInt()} ج.م',
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF166534),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.dark,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(
                  'إغلاق',
                  style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditCommissionDialog(
    PropertyModel prop,
    CommissionService commissionService,
    PropertyProvider propProvider,
  ) {
    bool useCustomRates =
        prop.ownerCommissionPercent != null || prop.studentCommissionPercent != null;
    double ownerPct =
        prop.ownerCommissionPercent ?? commissionService.ownerCommissionPercent;
    double studentPct =
        prop.studentCommissionPercent ?? commissionService.studentCommissionPercent;
    bool isOwnerFree = prop.isOwnerFeeFree;
    bool isStudentFree = prop.isStudentFeeFree;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          final isAllFree = isOwnerFree && isStudentFree;
          return AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            title: Text(
              'إعدادات نسبة الشقة',
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: AppColors.dark,
              ),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    prop.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.cairo(
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Master Free Switch for this property
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isAllFree
                          ? const Color(0xFFDCFCE7)
                          : AppColors.cardSoft,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isAllFree
                            ? const Color(0xFF86EFAC)
                            : AppColors.cardBorder,
                      ),
                    ),
                    child: SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'تحديد الشقة مجاناً للكل (رفع مجاناً)',
                        style: GoogleFonts.cairo(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.dark,
                        ),
                      ),
                      subtitle: Text(
                        'تظهر شارة "رفع مجاناً" وتظهر النسبة مشطوبة',
                        style: GoogleFonts.cairo(
                          fontSize: 10.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                      activeThumbColor: const Color(0xFF166534),
                      value: isAllFree,
                      onChanged: (val) {
                        setModalState(() {
                          isOwnerFree = val;
                          isStudentFree = val;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 8),

                  SwitchListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'إعفاء المالك فقط (رفع مجاني للمالك)',
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    activeThumbColor: AppColors.dark,
                    value: isOwnerFree,
                    onChanged: (val) => setModalState(() => isOwnerFree = val),
                  ),
                  SwitchListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'إعفاء الطالب فقط (بدون عربون حجز)',
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    activeThumbColor: AppColors.dark,
                    value: isStudentFree,
                    onChanged: (val) =>
                        setModalState(() => isStudentFree = val),
                  ),

                  const Divider(height: 16),

                  SwitchListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'تخصيص نسبة خاصة لهذه الشقة',
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.dark,
                      ),
                    ),
                    subtitle: Text(
                      useCustomRates
                          ? 'تستخدم نسب مخصصة لهذه الشقة'
                          : 'تستخدم النسبة العامة للمنصة تلقائياً',
                      style: GoogleFonts.cairo(
                        fontSize: 10.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                    activeThumbColor: AppColors.dark,
                    value: useCustomRates,
                    onChanged: (val) =>
                        setModalState(() => useCustomRates = val),
                  ),

                  if (useCustomRates) ...[
                    const SizedBox(height: 8),
                    _buildModalStepper(
                      label: 'نسبة المالك (${ownerPct.toInt()}% = ${CommissionService.computeAmount(prop.priceMonthly, ownerPct).toInt()} ج.م)',
                      value: ownerPct,
                      onChanged: (v) => setModalState(() => ownerPct = v),
                    ),
                    const SizedBox(height: 8),
                    _buildModalStepper(
                      label: 'نسبة الطالب (${studentPct.toInt()}% = ${CommissionService.computeAmount(prop.priceMonthly, studentPct).toInt()} ج.م)',
                      value: studentPct,
                      onChanged: (v) => setModalState(() => studentPct = v),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(
                  'إلغاء',
                  style: GoogleFonts.cairo(color: AppColors.textMuted),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.lime,
                  foregroundColor: AppColors.dark,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () async {
                  final nextStatus = (isOwnerFree && prop.status == 'pending')
                      ? 'active'
                      : prop.status;
                  final nextPaymentStatus =
                      isOwnerFree ? 'free' : prop.ownerPaymentStatus;

                  final updated = prop.copyWith(
                    ownerCommissionPercent: useCustomRates ? ownerPct : null,
                    clearOwnerCommissionPercent: !useCustomRates,
                    studentCommissionPercent:
                        useCustomRates ? studentPct : null,
                    clearStudentCommissionPercent: !useCustomRates,
                    isOwnerFeeFree: isOwnerFree,
                    isStudentFeeFree: isStudentFree,
                    ownerPaymentStatus: nextPaymentStatus,
                    status: nextStatus,
                  );

                  final messenger = ScaffoldMessenger.of(this.context);
                  await propProvider.updateProperty(updated);
                  if (ctx.mounted) Navigator.of(ctx).pop();
                  if (mounted) {
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(
                          'تم تحديث نسبة الشقة بنجاح ✔',
                          style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
                        ),
                        backgroundColor: const Color(0xFF166534),
                      ),
                    );
                  }
                },
                child: Text(
                  'حفظ التعديل',
                  style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildModalStepper({
    required String label,
    required double value,
    required ValueChanged<double> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.cardSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.cairo(
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              color: AppColors.dark,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () {
                  if (value >= 1) onChanged(value - 1);
                },
                icon: const Icon(Icons.remove_circle_outline, size: 22),
              ),
              Text(
                '${value.toInt()}%',
                style: GoogleFonts.cairo(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: AppColors.dark,
                ),
              ),
              IconButton(
                onPressed: () {
                  if (value < 50) onChanged(value + 1);
                },
                icon: const Icon(Icons.add_circle_outline, size: 22),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final propProvider = Provider.of<PropertyProvider>(context);
    final commissionService = Provider.of<CommissionService>(context);
    final allProps = propProvider.allProperties;

    final filtered = allProps.where((p) {
      if (_selectedFilter == 'تحت المراجعة') return p.status == 'pending';
      if (_selectedFilter == 'منشورة') return p.status == 'active';
      if (_selectedFilter == 'مرفوع بإيصال') {
        return p.ownerPaymentStatus == 'paid' &&
            (p.ownerTransferScreenshotUrl?.isNotEmpty ?? false);
      }
      if (_selectedFilter == 'مجانية') {
        return commissionService.isPropertyFreeBadgeVisible(p);
      }
      return true;
    }).toList();

    return RoleGuard(
      access: RoleAccess.adminOnly,
      child: Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_forward_ios,
            color: AppColors.dark,
            size: 18,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'إدارة الشقق والنسب (${allProps.length})',
          style: GoogleFonts.cairo(
            fontWeight: FontWeight.bold,
            fontSize: 16.5,
            color: AppColors.dark,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.dark),
            onPressed: () => propProvider.init(isAdmin: true),
          ),
        ],
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: _filters.map((filter) {
                final isSel = _selectedFilter == filter;
                return GestureDetector(
                  onTap: () => setState(() => _selectedFilter = filter),
                  child: Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isSel ? AppColors.lime : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSel ? AppColors.lime : AppColors.cardBorder,
                      ),
                    ),
                    child: Text(
                      filter,
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        fontWeight: isSel ? FontWeight.bold : FontWeight.w600,
                        color: AppColors.dark,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.dark,
              onRefresh: () => propProvider.init(isAdmin: true),
              child: filtered.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 80),
                        EmptyStateWidget(
                          title: 'لا توجد شقق في هذا القسم',
                          subtitle:
                              'تظهر هنا كل الوحدات السكنية المضافة لمراجعة النسب والإيصالات',
                        ),
                      ],
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final prop = filtered[index];
                        final ownerPct =
                            commissionService.effectiveOwnerPercent(prop);
                        final studentPct =
                            commissionService.effectiveStudentPercent(prop);
                        final isOwnerFree =
                            commissionService.isPropertyFreeForOwner(prop);
                        final isStudentFree =
                            commissionService.isPropertyFreeForStudent(prop);
                        final ownerFee =
                            commissionService.calculateOwnerFee(prop);
                        final studentDeposit =
                            commissionService.calculateStudentDeposit(prop);
                        final hasScreenshot =
                            (prop.ownerTransferScreenshotUrl ?? '').isNotEmpty;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.cardSoft,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: SizedBox(
                                      width: 64,
                                      height: 64,
                                      child: prop.images.isNotEmpty
                                          ? SknkSmartImage(
                                              imagePath: prop.images.first,
                                              fit: BoxFit.cover,
                                            )
                                          : Container(
                                              color: const Color(0xFFE8E2F8),
                                              child: const Icon(
                                                Icons.apartment,
                                                color: AppColors.dark,
                                              ),
                                            ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                prop.title,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: GoogleFonts.cairo(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 13.5,
                                                  color: AppColors.dark,
                                                ),
                                              ),
                                            ),
                                            StatusBadge(status: prop.status),
                                          ],
                                        ),
                                        Text(
                                          'المالك: ${prop.ownerName} • ${prop.priceMonthly.toInt()} ج.م / شهر',
                                          style: GoogleFonts.cairo(
                                            fontSize: 11.5,
                                            color: AppColors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border:
                                      Border.all(color: AppColors.cardBorder),
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            'نسبة المالك (للنشر):',
                                            style: GoogleFonts.cairo(
                                              fontSize: 11.5,
                                              color: AppColors.textMuted,
                                            ),
                                          ),
                                        ),
                                        if (isOwnerFree)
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
                                              Text(
                                                'رفع مجاناً',
                                                style: GoogleFonts.cairo(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.bold,
                                                  color:
                                                      const Color(0xFF166534),
                                                ),
                                              ),
                                            ],
                                          )
                                        else
                                          Text(
                                            '${ownerPct.toInt()}% (${ownerFee.toInt()} ج.م)',
                                            style: GoogleFonts.cairo(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.dark,
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            'نسبة الطالب (عربون الحجز):',
                                            style: GoogleFonts.cairo(
                                              fontSize: 11.5,
                                              color: AppColors.textMuted,
                                            ),
                                          ),
                                        ),
                                        if (isStudentFree)
                                          Row(
                                            children: [
                                              Text(
                                                '${studentPct.toInt()}%',
                                                style: GoogleFonts.cairo(
                                                  fontSize: 11.5,
                                                  color: AppColors.textMuted,
                                                  decoration:
                                                      TextDecoration.lineThrough,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                'رفع مجاناً (0 ج.م)',
                                                style: GoogleFonts.cairo(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.bold,
                                                  color:
                                                      const Color(0xFF166534),
                                                ),
                                              ),
                                            ],
                                          )
                                        else
                                          Text(
                                            '${studentPct.toInt()}% (${studentDeposit.toInt()} ج.م)',
                                            style: GoogleFonts.cairo(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.dark,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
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
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                      onPressed: () =>
                                          _showEditCommissionDialog(
                                        prop,
                                        commissionService,
                                        propProvider,
                                      ),
                                      icon: const Icon(
                                        Icons.percent_rounded,
                                        size: 15,
                                      ),
                                      label: Text(
                                        'النسبة / مجاناً',
                                        style: GoogleFonts.cairo(
                                          fontSize: 11.5,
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
                                        foregroundColor: hasScreenshot
                                            ? const Color(0xFF166534)
                                            : AppColors.textMuted,
                                        side: BorderSide(
                                          color: hasScreenshot
                                              ? const Color(0xFFBBF7D0)
                                              : AppColors.cardBorder,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                      onPressed: () =>
                                          _showScreenshotDialog(prop),
                                      icon: const Icon(
                                        Icons.receipt_long_outlined,
                                        size: 15,
                                      ),
                                      label: Text(
                                        hasScreenshot
                                            ? 'فحص الإسكرين'
                                            : 'بدون إيصال',
                                        style: GoogleFonts.cairo(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: prop.status == 'active'
                                            ? Colors.white
                                            : AppColors.lime,
                                        foregroundColor: AppColors.dark,
                                        elevation: 0,
                                        side: prop.status == 'active'
                                            ? const BorderSide(
                                                color: AppColors.cardBorder,
                                              )
                                            : BorderSide.none,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                      onPressed: () async {
                                        final newStatus =
                                            prop.status == 'active'
                                                ? 'pending'
                                                : 'active';
                                        await propProvider.updateProperty(
                                          prop.copyWith(status: newStatus),
                                        );
                                      },
                                      child: Text(
                                        prop.status == 'active'
                                            ? 'إيقاف للمراجعة'
                                            : 'اعتماد ونشر الشقة',
                                        style: GoogleFonts.cairo(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    onPressed: () =>
                                        propProvider.deleteProperty(prop.id),
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: Color(0xFFE11D48),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}
