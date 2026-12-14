import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/models/viewing_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/property_provider.dart';
import '../../../providers/viewing_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/role_guard.dart';
import '../../widgets/sknk_smart_image.dart';
import '../../widgets/status_badge.dart';

class AdminViewingsScreen extends StatefulWidget {
  const AdminViewingsScreen({super.key});

  @override
  State<AdminViewingsScreen> createState() => _AdminViewingsScreenState();
}

class _AdminViewingsScreenState extends State<AdminViewingsScreen> {
  String _selectedFilter = 'الكل';
  final List<String> _filters = [
    'الكل',
    'قيد مراجعة التحويل',
    'حجوزات مؤكدة',
    'مرفوضة',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
      if (RoleRouter.canAccess(user, RoleAccess.adminOnly)) {
        Provider.of<ViewingProvider>(context, listen: false).fetchAllForAdmin();
      }
    });
  }

  Future<void> _openWhatsApp(String phone, String msg) async {
    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanPhone.isEmpty) return;
    final fullPhone = cleanPhone.startsWith('0') ? '2$cleanPhone' : cleanPhone;
    final uri = Uri.parse(
      'https://wa.me/$fullPhone?text=${Uri.encodeComponent(msg)}',
    );
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {}
  }

  void _showScreenshotDialog(ViewingModel booking) {
    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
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
                    Text(
                      'فحص سكرين تحويل فودافون كاش',
                      style: GoogleFonts.cairo(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.dark,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 20),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: booking.transferScreenshotUrl != null && booking.transferScreenshotUrl!.isNotEmpty
                      ? SknkSmartImage(
                          imagePath: booking.transferScreenshotUrl!,
                          height: 260,
                          width: double.infinity,
                          fit: BoxFit.contain,
                        )
                      : Container(
                          height: 160,
                          color: AppColors.cardSoft,
                          child: Center(
                            child: Text(
                              'لم يتم إرفاق سكرين شوت التحويل',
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
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'المبلغ المطلوب: ${booking.bookingPrice.toInt()} ج.م',
                        style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.dark),
                      ),
                      Text(
                        'المحفظة: 01037864619',
                        style: GoogleFonts.cairo(fontWeight: FontWeight.w600, fontSize: 12, color: AppColors.dark),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.dark,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text('إغلاق الفحص', style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showStudentIdCardDialog(ViewingModel viewing) {
    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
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
                    Text(
                      'كارنيه الطالب (للأدمن فقط)',
                      style: GoogleFonts.cairo(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.dark,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 20),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: viewing.studentIdCardUrl != null && viewing.studentIdCardUrl!.isNotEmpty
                      ? SknkSmartImage(
                          imagePath: viewing.studentIdCardUrl!,
                          height: 220,
                          width: double.infinity,
                          fit: BoxFit.contain,
                        )
                      : Container(
                          height: 150,
                          color: AppColors.cardSoft,
                          child: Center(
                            child: Text(
                              'لم يتم إرفاق صورة الكارنيه',
                              style: GoogleFonts.cairo(color: AppColors.textMuted),
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.dark,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text('إغلاق الفحص', style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewingProvider = Provider.of<ViewingProvider>(context);
    final bookings = viewingProvider.adminViewings;

    final filtered = bookings.where((b) {
      if (_selectedFilter == 'قيد مراجعة التحويل') return b.status == 'pending';
      if (_selectedFilter == 'حجوزات مؤكدة') return b.status == 'accepted';
      if (_selectedFilter == 'مرفوضة') return b.status == 'rejected';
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
          icon: const Icon(Icons.arrow_forward_ios, color: AppColors.dark, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'مراجعة الحجوزات وإيصالات التحويل (${bookings.length})',
          style: GoogleFonts.cairo(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: AppColors.dark,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.dark),
            tooltip: 'تحديث الحجوزات',
            onPressed: () => viewingProvider.fetchAllForAdmin(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Chips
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
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSel ? AppColors.lime : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSel ? AppColors.lime : AppColors.cardBorder,
                        width: 1.2,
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

          // Bookings List
          Expanded(
            child: viewingProvider.isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.dark),
                  )
                : RefreshIndicator(
                    color: AppColors.dark,
                    onRefresh: () => viewingProvider.fetchAllForAdmin(),
                    child: filtered.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: const [
                              SizedBox(height: 80),
                              EmptyStateWidget(
                                title: 'لا توجد حجوزات في هذا القسم',
                                subtitle:
                                    'تظهر هنا طلبات الحجز المعلقة والمدفوعات التي يرسلها الطلاب للمراجعة',
                              ),
                            ],
                          )
                        : ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final item = filtered[index];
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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    item.propertyTitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.dark),
                                  ),
                                ),
                                StatusBadge(status: item.status),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'الطالب: ${item.studentName} (${item.studentPhone})',
                              style: GoogleFonts.cairo(fontSize: 12, color: AppColors.textMuted),
                            ),
                            Text(
                              'مبلغ العربون: ${item.bookingPrice.toInt()} ج.م • موعد المعاينة: ${item.date}',
                              style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.dark),
                            ),
                            const SizedBox(height: 10),

                            // Coordinator WhatsApp Actions (Admin Only)
                            Builder(
                              builder: (ctx) {
                                final props = Provider.of<PropertyProvider>(ctx, listen: false).allProperties;
                                final matchedProp = props.where((p) => p.id == item.propertyId).firstOrNull;
                                final ownerPhone = matchedProp?.ownerPhone ?? '';
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          style: OutlinedButton.styleFrom(
                                            backgroundColor: Colors.white,
                                            foregroundColor: const Color(0xFF166534),
                                            side: const BorderSide(color: Color(0xFFBBF7D0)),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                          ),
                                          onPressed: item.studentPhone.isEmpty
                                              ? null
                                              : () => _openWhatsApp(
                                                    item.studentPhone,
                                                    'مرحباً ${item.studentName}، معك إدارة سكنك لتنسيق معاينة (${item.propertyTitle}) في موعد ${item.date}',
                                                  ),
                                          icon: const Icon(Icons.chat, size: 15),
                                          label: Text('واتساب الطالب', style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.bold)),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          style: OutlinedButton.styleFrom(
                                            backgroundColor: Colors.white,
                                            foregroundColor: AppColors.dark,
                                            side: const BorderSide(color: AppColors.cardBorder),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                          ),
                                          onPressed: ownerPhone.isEmpty
                                              ? null
                                              : () => _openWhatsApp(
                                                    ownerPhone,
                                                    'مرحباً ${item.ownerName}، معك إدارة سكنك لتنسيق معاينة (${item.propertyTitle}) للطالب ${item.studentName} يوم ${item.date}',
                                                  ),
                                          icon: const Icon(Icons.apartment_rounded, size: 15),
                                          label: Text(
                                            ownerPhone.isEmpty ? 'رقم المالك غير مسجل' : 'واتساب المالك',
                                            style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),

                            // Verification buttons
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: AppColors.dark,
                                      side: const BorderSide(color: AppColors.cardBorder),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                    onPressed: () => _showScreenshotDialog(item),
                                    child: Text('فحص الإشعار', style: GoogleFonts.cairo(fontSize: 11.5, fontWeight: FontWeight.bold)),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: AppColors.dark,
                                      side: const BorderSide(color: AppColors.cardBorder),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                    onPressed: () => _showStudentIdCardDialog(item),
                                    child: Text('كارنيه الطالب', style: GoogleFonts.cairo(fontSize: 11.5, fontWeight: FontWeight.bold)),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // Actions: Approve / Reject
                            if (item.status == 'pending')
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.lime,
                                        foregroundColor: AppColors.dark,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      ),
                                      onPressed: () async {
                                        await viewingProvider.updateStatus(item.id, 'accepted');
                                      },
                                      child: Text('اعتماد الحجز', style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.bold)),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        backgroundColor: Colors.white,
                                        foregroundColor: const Color(0xFFE11D48),
                                        side: const BorderSide(color: Color(0xFFE11D48)),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      ),
                                      onPressed: () async {
                                        await viewingProvider.updateStatus(item.id, 'rejected');
                                      },
                                      child: Text('رفض الطلب', style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.bold)),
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
