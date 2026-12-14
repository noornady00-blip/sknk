import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/services/admin_service.dart';
import '../../../core/services/commission_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/property_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/role_guard.dart';

class AdminFinanceScreen extends StatefulWidget {
  const AdminFinanceScreen({super.key});

  @override
  State<AdminFinanceScreen> createState() => _AdminFinanceScreenState();
}

class _AdminFinanceScreenState extends State<AdminFinanceScreen> {
  final AdminService _adminService = AdminService();
  final TextEditingController _walletController = TextEditingController();

  List<FinancialRecord> _records = [];
  bool _isLoading = true;

  double _ownerRate = 10.0;
  double _studentRate = 5.0;
  bool _isOwnerFree = false;
  bool _isStudentFree = false;

  @override
  void initState() {
    super.initState();
    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
    if (RoleRouter.canAccess(user, RoleAccess.adminOnly)) {
      _load();
    } else {
      _isLoading = false;
    }
  }

  @override
  void dispose() {
    _walletController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final commissionService =
        Provider.of<CommissionService>(context, listen: false);
    final propProvider = Provider.of<PropertyProvider?>(context, listen: false);

    final list = await _adminService.fetchFinancialRecords();
    await commissionService.init();
    if (propProvider != null && propProvider.allProperties.isEmpty) {
      await propProvider.init(isAdmin: true);
    }

    if (mounted) {
      setState(() {
        _records = list;
        _ownerRate = commissionService.ownerCommissionPercent;
        _studentRate = commissionService.studentCommissionPercent;
        _isOwnerFree = commissionService.isOwnerFree;
        _isStudentFree = commissionService.isStudentFree;
        _walletController.text = commissionService.paymentWalletNumber;
        _isLoading = false;
      });
    }
  }

  double get _totalVolume =>
      _records.fold(0.0, (sum, r) => sum + r.totalAmount);
  double get _collectedCommission => _records
      .where((r) => r.status == 'محصلة')
      .fold(0.0, (sum, r) => sum + r.commissionAmount);
  double get _pendingCommission => _records
      .where((r) => r.status != 'محصلة')
      .fold(0.0, (sum, r) => sum + r.commissionAmount);

  Future<void> _saveRates() async {
    final commissionService =
        Provider.of<CommissionService>(context, listen: false);
    final wallet = _walletController.text.trim().isNotEmpty
        ? _walletController.text.trim()
        : CommissionService.defaultWalletNumber;

    await commissionService.updateCommissions(
      ownerPercent: _ownerRate,
      studentPercent: _studentRate,
      isOwnerFree: _isOwnerFree,
      isStudentFree: _isStudentFree,
      paymentWalletNumber: wallet,
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'تم حفظ وتطبيق نسب الشقق وإعدادات الدفع المجاني/المدفوع بنجاح ✔',
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
          ),
          backgroundColor: const Color(0xFF166534),
        ),
      );
    }
  }

  void _showAddTransactionDialog() {
    final titleCtrl = TextEditingController();
    final partyNameCtrl = TextEditingController();
    final partyPhoneCtrl = TextEditingController();
    final propertyTitleCtrl = TextEditingController();
    final totalAmountCtrl = TextEditingController();
    final commissionCtrl = TextEditingController();
    String selectedRole = 'مالك';
    const String selectedStatus = 'محصلة';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            'تسجيل معاملة مالية جديدة',
            style: GoogleFonts.cairo(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: AppColors.dark,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedRole,
                  decoration: InputDecoration(
                    labelText: 'الطرف المعني',
                    labelStyle: GoogleFonts.cairo(fontSize: 12),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'مالك', child: Text('حساب مالك')),
                    DropdownMenuItem(value: 'طالب', child: Text('حساب طالب')),
                  ],
                  onChanged: (val) =>
                      setModalState(() => selectedRole = val ?? 'مالك'),
                ),
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(
                    labelText: 'بيان المعاملة',
                    hintText: 'مثال: نسبة نشر شقة طلابية',
                    labelStyle: GoogleFonts.cairo(fontSize: 12),
                  ),
                ),
                TextField(
                  controller: partyNameCtrl,
                  decoration: InputDecoration(
                    labelText: 'اسم العميل / الطرف',
                    labelStyle: GoogleFonts.cairo(fontSize: 12),
                  ),
                ),
                TextField(
                  controller: totalAmountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'إجمالي المبلغ (ج.م)',
                    labelStyle: GoogleFonts.cairo(fontSize: 12),
                  ),
                ),
                TextField(
                  controller: commissionCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'عمولة سكنك (ج.م)',
                    labelStyle: GoogleFonts.cairo(fontSize: 12),
                  ),
                ),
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
                backgroundColor: AppColors.dark,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () async {
                if (titleCtrl.text.trim().isEmpty ||
                    totalAmountCtrl.text.trim().isEmpty) {
                  return;
                }
                final rec = FinancialRecord(
                  id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
                  title: titleCtrl.text.trim(),
                  partyName: partyNameCtrl.text.trim().isNotEmpty
                      ? partyNameCtrl.text.trim()
                      : 'عميل سكنك',
                  partyRole: selectedRole,
                  partyPhone: partyPhoneCtrl.text.trim(),
                  propertyTitle: propertyTitleCtrl.text.trim(),
                  totalAmount:
                      double.tryParse(totalAmountCtrl.text.trim()) ?? 0.0,
                  commissionAmount:
                      double.tryParse(commissionCtrl.text.trim()) ?? 0.0,
                  status: selectedStatus,
                  date: DateTime.now(),
                );
                await _adminService.addFinancialRecord(rec);
                if (ctx.mounted) Navigator.of(ctx).pop();
                _load();
              },
              child: Text(
                'حفظ المعاملة',
                style: GoogleFonts.cairo(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final propProvider = Provider.of<PropertyProvider?>(context);
    final listingFeesTotal = (propProvider?.allProperties ?? [])
        .where((p) => p.ownerPaymentStatus == 'paid')
        .fold(0.0, (sum, p) => sum + p.ownerFeeAmount);
    final isAllFree = _isOwnerFree && _isStudentFree;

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
          'الحسابات والمالية والعمولات',
          style: GoogleFonts.cairo(
            fontWeight: FontWeight.bold,
            fontSize: 17,
            color: AppColors.dark,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: AppColors.dark),
            tooltip: 'تسجيل معاملة',
            onPressed: _showAddTransactionDialog,
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.dark),
              )
            : SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Commission & Free Mode Adjustment Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.cardSoft,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'نسبة المنصة لكل شقة وإعدادات المجانية',
                            style: GoogleFonts.cairo(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.dark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'تُحسب النسبة تلقائياً على إيجار كل شقة: يدفعها الطالب كعربون حجز، ويدفعها المالك لإضافة ونشر شقته.',
                            style: GoogleFonts.cairo(
                              fontSize: 11,
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Master Free Toggle (رفع مجاناً للجميع)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isAllFree
                                  ? const Color(0xFFDCFCE7)
                                  : Colors.white,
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
                                'تحديد مجاناً للكل (رفع مجاناً)',
                                style: GoogleFonts.cairo(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.dark,
                                ),
                              ),
                              subtitle: Text(
                                'يُظهر للكل «رفع مجاناً» وتظهر النسبة مشطوبة بدون دفع',
                                style: GoogleFonts.cairo(
                                  fontSize: 10.5,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              activeThumbColor: const Color(0xFF166534),
                              value: isAllFree,
                              onChanged: (val) {
                                setState(() {
                                  _isOwnerFree = val;
                                  _isStudentFree = val;
                                });
                              },
                            ),
                          ),
                          const SizedBox(height: 12),

                          Row(
                            children: [
                              Expanded(
                                child: _buildRateAdjuster(
                                  label: 'نسبة المالك (%)',
                                  value: _ownerRate,
                                  isFree: _isOwnerFree,
                                  onChanged: (v) =>
                                      setState(() => _ownerRate = v),
                                  onFreeChanged: (val) =>
                                      setState(() => _isOwnerFree = val),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _buildRateAdjuster(
                                  label: 'نسبة الطالب (%)',
                                  value: _studentRate,
                                  isFree: _isStudentFree,
                                  onChanged: (v) =>
                                      setState(() => _studentRate = v),
                                  onFreeChanged: (val) =>
                                      setState(() => _isStudentFree = val),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Wallet Number Input
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: TextField(
                              controller: _walletController,
                              keyboardType: TextInputType.phone,
                              style: GoogleFonts.cairo(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.dark,
                              ),
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                labelText:
                                    'رقم محفظة استلام نسبة المنصة (فودافون كاش)',
                                labelStyle: GoogleFonts.cairo(
                                  fontSize: 11.5,
                                  color: AppColors.textMuted,
                                ),
                                prefixIcon: const Icon(
                                  Icons.phone_android_rounded,
                                  color: AppColors.dark,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          CustomButton(
                            text: 'حفظ وتطبيق النسب والإعدادات',
                            isLime: true,
                            height: 44,
                            onPressed: _saveRates,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Financial Metrics
                    Row(
                      children: [
                        _buildMetricTile(
                          'رسوم نشر الشقق',
                          '${listingFeesTotal.toInt()} ج.م',
                          Icons.apartment_rounded,
                        ),
                        const SizedBox(width: 8),
                        _buildMetricTile(
                          'العمولات المحصلة',
                          '${(_collectedCommission + listingFeesTotal).toInt()} ج.م',
                          Icons.check_circle_outline,
                        ),
                        const SizedBox(width: 8),
                        _buildMetricTile(
                          'المعلقة',
                          '${_pendingCommission.toInt()} ج.م',
                          Icons.hourglass_empty,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    Text(
                      'سجل المعاملات والتحصيلات (${_records.length} • إجمالي ${_totalVolume.toInt()} ج.م)',
                      style: GoogleFonts.cairo(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.dark,
                      ),
                    ),
                    const SizedBox(height: 8),

                    if (_records.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppColors.cardSoft,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Center(
                          child: Text(
                            'لا توجد معاملات إضافية مسجلة حالياً',
                            style: GoogleFonts.cairo(color: AppColors.textMuted),
                          ),
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _records.length,
                        itemBuilder: (context, index) {
                          final r = _records[index];
                          final isCollected = r.status == 'محصلة';
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.cardSoft,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      r.title,
                                      style: GoogleFonts.cairo(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                        color: AppColors.dark,
                                      ),
                                    ),
                                    Text(
                                      '${r.partyName} (${r.partyRole})',
                                      style: GoogleFonts.cairo(
                                        fontSize: 11,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '${r.commissionAmount.toInt()} ج.م',
                                      style: GoogleFonts.cairo(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 14,
                                        color: AppColors.dark,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isCollected
                                            ? const Color(0xFFDCFCE7)
                                            : const Color(0xFFFEF3C7),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        r.status,
                                        style: GoogleFonts.cairo(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: isCollected
                                              ? const Color(0xFF166534)
                                              : const Color(0xFF92400E),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
      ),
      ),
    );
  }

  Widget _buildRateAdjuster({
    required String label,
    required double value,
    required bool isFree,
    required ValueChanged<double> onChanged,
    required ValueChanged<bool> onFreeChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: GoogleFonts.cairo(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: AppColors.dark,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () {
                  if (value > 1) onChanged(value - 1);
                },
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: AppColors.cardSoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.remove,
                    size: 14,
                    color: AppColors.dark,
                  ),
                ),
              ),
              Text(
                '${value.toInt()}%',
                style: GoogleFonts.cairo(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: isFree ? AppColors.textMuted : AppColors.dark,
                  decoration:
                      isFree ? TextDecoration.lineThrough : TextDecoration.none,
                ),
              ),
              GestureDetector(
                onTap: () => onChanged(value + 1),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: AppColors.cardSoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.add,
                    size: 14,
                    color: AppColors.dark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          GestureDetector(
            onTap: () => onFreeChanged(!isFree),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 4),
              decoration: BoxDecoration(
                color:
                    isFree ? const Color(0xFFDCFCE7) : AppColors.cardSoft,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                isFree ? 'رفع مجاناً ✔' : 'تعيين مجاناً',
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                  color: isFree ? const Color(0xFF166534) : AppColors.textMuted,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricTile(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.cardSoft,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          children: [
            Icon(icon, size: 18, color: AppColors.dark),
            const SizedBox(height: 4),
            Text(
              value,
              style: GoogleFonts.cairo(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.dark,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.cairo(
                fontSize: 9.5,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
