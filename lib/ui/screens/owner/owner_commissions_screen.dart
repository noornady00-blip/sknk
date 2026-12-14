import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/models/contract_model.dart';
import '../../../core/services/commission_service.dart';
import '../../../core/services/contract_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/property_provider.dart';
import '../../widgets/role_guard.dart';
import '../../widgets/status_badge.dart';
import 'my_properties_screen.dart';

class OwnerCommissionsScreen extends StatefulWidget {
  const OwnerCommissionsScreen({super.key});

  @override
  State<OwnerCommissionsScreen> createState() => _OwnerCommissionsScreenState();
}

class _OwnerCommissionsScreenState extends State<OwnerCommissionsScreen> {
  final ContractService _contractService = ContractService();
  List<ContractModel> _contracts = [];

  @override
  void initState() {
    super.initState();
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final user = auth.currentUser;
    if (RoleRouter.canAccess(user, RoleAccess.ownerOnly)) {
      _loadContracts(user?.uid ?? '');
    }
  }

  Future<void> _loadContracts(String ownerId) async {
    if (ownerId.isEmpty) return;
    final list = await _contractService.fetchContracts(ownerId: ownerId);
    if (mounted) {
      setState(() => _contracts = list);
    }
  }

  void _showSubmitReceiptDialog(
    ContractModel contract,
    String walletNumber,
  ) {
    final referenceController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            'إرفاق إثبات سداد العمولة',
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(
              fontWeight: FontWeight.bold,
              color: AppColors.dark,
              fontSize: 16,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'قيمة العمولة المستحقة: ${contract.commissionAmount.toInt()} ج.م',
                style: GoogleFonts.cairo(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.dark,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'فودافون كاش المنصة: $walletNumber',
                style: GoogleFonts.cairo(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF166534),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: referenceController,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                style: GoogleFonts.cairo(fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'رقم مرجع التحويل أو اسم المحول...',
                  hintStyle: GoogleFonts.cairo(
                    fontSize: 12,
                    color: AppColors.textPlaceholder,
                  ),
                  filled: true,
                  fillColor: AppColors.cardSoft,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.cardBorder),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'إلغاء',
                style: GoogleFonts.cairo(color: AppColors.textMuted),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.dark,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () async {
                final ref = referenceController.text.trim();
                if (ref.isEmpty) return;

                await _contractService.submitCommissionReceipt(
                  contract.id,
                  'تحويل برقم مرجع: $ref',
                );

                if (context.mounted) {
                  Navigator.of(context).pop();
                  setState(() {
                    final auth = Provider.of<AuthProvider>(
                      context,
                      listen: false,
                    );
                    _contracts = _contractService.getContractsForOwner(
                      auth.currentUser?.uid ?? '',
                    );
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'تم رفع إثبات السداد! جارٍ مراجعة الإدارة واعتماد الإيصال الرسمي.',
                        style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
                      ),
                      backgroundColor: const Color(0xFF166534),
                    ),
                  );
                }
              },
              child: Text(
                'تأكيد الإرسال',
                style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final commissionService = Provider.of<CommissionService>(context);
    final propertyProvider = Provider.of<PropertyProvider>(context);
    final ownerId = auth.currentUser?.uid ?? '';
    final ownerProps = propertyProvider.getPropertiesForOwner(ownerId);

    double totalDue = 0;
    double totalPaid = 0;

    for (final c in _contracts) {
      if (c.commissionStatus == 'paid') {
        totalPaid += c.commissionAmount;
      } else {
        totalDue += c.commissionAmount;
      }
    }

    for (final p in ownerProps) {
      final isFree = commissionService.isPropertyFreeForOwner(p) ||
          p.ownerPaymentStatus == 'free';
      if (isFree) continue;
      final fee = p.ownerFeeAmount > 0
          ? p.ownerFeeAmount
          : commissionService.calculateOwnerFee(p);
      if (p.ownerPaymentStatus == 'paid' || p.status == 'active') {
        totalPaid += fee;
      } else {
        totalDue += fee;
      }
    }

    final ownerPct = commissionService.ownerCommissionPercent;
    final isOwnerFree = commissionService.isOwnerFree;
    final walletNumber = commissionService.paymentWalletNumber;

    return RoleGuard(
      access: RoleAccess.ownerOnly,
      child: Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'متابعة العمولات والتحصيلات',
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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Summary Cards
              Row(
                children: [
                  Expanded(
                    child: Container(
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
                            'المستحقات قيد الدفع',
                            style: GoogleFonts.cairo(
                              fontSize: 11.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${totalDue.toInt()} ج.م',
                            style: GoogleFonts.cairo(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: AppColors.dark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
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
                            'النسب المسددة',
                            style: GoogleFonts.cairo(
                              fontSize: 11.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${totalPaid.toInt()} ج.م',
                            style: GoogleFonts.cairo(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: const Color(0xFF166534),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Owner Policy Info Note
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isOwnerFree
                      ? const Color(0xFFF0FDF4)
                      : AppColors.lavenderNotice,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isOwnerFree
                        ? const Color(0xFFBBF7D0)
                        : const Color(0xFFD8CCF1),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      isOwnerFree
                          ? Icons.verified_rounded
                          : Icons.info_outline,
                      color: isOwnerFree
                          ? const Color(0xFF166534)
                          : const Color(0xFF7C3AED),
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: isOwnerFree
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'نسبة المالك: ',
                                      style: GoogleFonts.cairo(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFF166534),
                                      ),
                                    ),
                                    Text(
                                      '${ownerPct.toInt()}%',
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
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w900,
                                          color: AppColors.dark,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'أعلنت الإدارة رفع الشقق مجاناً حالياً — يمكنك إضافة ونشر وحداتك بدون رسوم.',
                                  style: GoogleFonts.cairo(
                                    fontSize: 11.5,
                                    color: const Color(0xFF166534),
                                  ),
                                ),
                              ],
                            )
                          : Text(
                              'نسبة المنصة للمالك لإضافة الشقة: ${ownerPct.toInt()}% من الإيجار الشهري للشقة تُحول إلى رقم $walletNumber مع رفع إسكرين التحويل بجانب الشقة لتُنشر تلقائياً.',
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

              // Property Upload Fees Section
              Text(
                'رسوم نشر الشقق (${ownerProps.length})',
                style: GoogleFonts.cairo(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.dark,
                ),
              ),
              const SizedBox(height: 8),

              if (ownerProps.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.cardSoft,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Center(
                    child: Text(
                      'لم تقم برفع أي شقق بعد',
                      style: GoogleFonts.cairo(
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: ownerProps.length,
                  itemBuilder: (context, index) {
                    final prop = ownerProps[index];
                    final propPct =
                        commissionService.effectiveOwnerPercent(prop);
                    final propFree =
                        commissionService.isPropertyFreeForOwner(prop) ||
                            prop.ownerPaymentStatus == 'free';
                    final fee = prop.ownerFeeAmount > 0
                        ? prop.ownerFeeAmount
                        : commissionService.calculateOwnerFee(prop);
                    final isPending = prop.status == 'pending';

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.cardSoft,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              if (propFree)
                                Row(
                                  children: [
                                    Text(
                                      '${propPct.toInt()}%',
                                      style: GoogleFonts.cairo(
                                        fontSize: 12,
                                        color: AppColors.textMuted,
                                        decoration: TextDecoration.lineThrough,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'رفع مجاناً (0 ج.م)',
                                      style: GoogleFonts.cairo(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFF166534),
                                      ),
                                    ),
                                  ],
                                )
                              else
                                Text(
                                  'نسبة المنصة (${propPct.toInt()}%): ${fee.toInt()} ج.م',
                                  style: GoogleFonts.cairo(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.dark,
                                  ),
                                ),
                              if (isPending && !propFree)
                                TextButton(
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const MyPropertiesScreen(),
                                      ),
                                    );
                                  },
                                  child: Text(
                                    'إرسال الإسكرين للنشر',
                                    style: GoogleFonts.cairo(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF92400E),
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

              if (_contracts.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  'سجل التعاقدات (${_contracts.length})',
                  style: GoogleFonts.cairo(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.dark,
                  ),
                ),
                const SizedBox(height: 8),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _contracts.length,
                  itemBuilder: (context, index) {
                    final item = _contracts[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.cardSoft,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                item.propertyTitle,
                                style: GoogleFonts.cairo(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13.5,
                                  color: AppColors.dark,
                                ),
                              ),
                              StatusBadge(status: item.commissionStatus),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'قيمة العمولة: ${item.commissionAmount.toInt()} ج.م',
                                style: GoogleFonts.cairo(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.dark,
                                ),
                              ),
                              if (item.commissionStatus != 'paid')
                                TextButton(
                                  onPressed: () => _showSubmitReceiptDialog(
                                    item,
                                    walletNumber,
                                  ),
                                  child: Text(
                                    'إرفاق إثبات السداد',
                                    style: GoogleFonts.cairo(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.dark,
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
            ],
          ),
        ),
      ),
      ),
    );
  }
}
