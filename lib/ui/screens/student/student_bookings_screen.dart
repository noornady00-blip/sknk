import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/models/viewing_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/viewing_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/role_guard.dart';
import '../../widgets/sknk_smart_image.dart';
import '../../widgets/status_badge.dart';
import '../auth/login_screen.dart';

class StudentBookingsScreen extends StatelessWidget {
  const StudentBookingsScreen({super.key});

  void _showScreenshotDialog(BuildContext context, ViewingModel item) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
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
                    'إشعار تحويل فودافون كاش',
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
                child:
                    item.transferScreenshotUrl != null &&
                        item.transferScreenshotUrl!.isNotEmpty
                    ? SknkSmartImage(
                        imagePath: item.transferScreenshotUrl!,
                        height: 260,
                        width: double.infinity,
                        fit: BoxFit.contain,
                      )
                    : Container(
                        height: 160,
                        color: AppColors.cardSoft,
                        child: Center(
                          child: Text(
                            'لم يتم العثور على صورة الإشعار',
                            style: GoogleFonts.cairo(
                              color: AppColors.textMuted,
                            ),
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
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'المبلغ: ${item.bookingPrice.toInt()} ج.م',
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.bold,
                        color: AppColors.dark,
                      ),
                    ),
                    Text(
                      'المحفظة: ${item.vodafoneCashNumber}',
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.w600,
                        color: AppColors.dark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _contactSupport(BuildContext context) async {
    final uri = Uri.parse(
      'https://wa.me/201037864619?text=مرحباً، أود الاستفسار بخصوص حجز السكن في منصة سكنك',
    );
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'رقم الدعم الفني: 01037864619',
              style: GoogleFonts.cairo(),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.currentUser;
    final viewingProvider = Provider.of<ViewingProvider>(context);
    final bookings = user == null ? <ViewingModel>[] : viewingProvider.viewings;

    return RoleGuard(
      access: RoleAccess.studentOrGuest,
      child: Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'حجوزات السكن والمدفوعات',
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
        child: Column(
          children: [
            // Escrow Guarantee Notice Banner (Match 08-student-tab-bookings.png)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.lavenderNotice,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFD8CCF1), width: 1.0),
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
                    child: RichText(
                      text: TextSpan(
                        style: GoogleFonts.cairo(
                          fontSize: 11.5,
                          color: const Color(0xFF4C1D95),
                          height: 1.45,
                        ),
                        children: const [
                          TextSpan(
                            text: 'ضمان وحماية سكنك: ',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          TextSpan(
                            text: 'عربون الحجز (حسب نسبة الشقة) يظل معلقاً ومحفوظاً لدى إدارة المنصة حتى إتمام المعاينة، والمبلغ مسترد بالكامل عند عدم الاتفاق.',
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Bookings List
            Expanded(
              child: user == null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.bookmark_border_rounded,
                              size: 48,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'سجّل الدخول لعرض حجوزاتك',
                              style: GoogleFonts.cairo(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.dark,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'قم بتسجيل الدخول بحساب طالب لمتابعة طلبات المعاينة وحالة العربون.',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.cairo(
                                fontSize: 12.5,
                                color: AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.of(context).pushAndRemoveUntil(
                                  MaterialPageRoute(
                                    builder: (_) => const LoginScreen(),
                                  ),
                                  (route) => false,
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.lime,
                                foregroundColor: AppColors.dark,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 10,
                                ),
                              ),
                              child: Text(
                                'تسجيل الدخول',
                                style: GoogleFonts.cairo(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : bookings.isEmpty
                      ? const EmptyStateWidget(
                          title: 'لا توجد حجوزات سكن حالياً',
                          subtitle:
                              'عند حجز أي سكن طلابي وتحويل العربون، ستتمكن من متابعة حالة الحجز هنا',
                        )
                      : RefreshIndicator(
                          color: AppColors.dark,
                          onRefresh: () =>
                              viewingProvider.fetchViewings(user.uid, false),
                          child: ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      itemCount: bookings.length,
                      itemBuilder: (context, index) {
                        final item = bookings[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.cardSoft,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: AppColors.cardBorder,
                              width: 1.0,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.propertyTitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.cairo(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: AppColors.dark,
                                      ),
                                    ),
                                  ),
                                  StatusBadge(status: item.status),
                                ],
                              ),
                              const SizedBox(height: 8),

                              // Date and Details Row
                              Row(
                                children: [
                                  const Icon(
                                    Icons.event_outlined,
                                    size: 14,
                                    color: AppColors.textMuted,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'تاريخ المعاينة: ${item.viewingDate} (${item.viewingTime})',
                                    style: GoogleFonts.cairo(
                                      fontSize: 12,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),

                              // Amount Box
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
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
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      item.bookingPrice > 0
                                          ? 'مبلغ العربون: ${item.bookingPrice.toInt()} ج.م'
                                          : 'عربون مجاني (0 ج.م)',
                                      style: GoogleFonts.cairo(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                        color: item.bookingPrice > 0
                                            ? AppColors.dark
                                            : const Color(0xFF166534),
                                      ),
                                    ),
                                    Text(
                                      item.bookingPrice > 0
                                          ? 'المحفظة: ${item.vodafoneCashNumber}'
                                          : 'بدون تحويل',
                                      style: GoogleFonts.cairo(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),

                              // Action Buttons
                              Row(
                                children: [
                                  if (item.bookingPrice > 0 ||
                                      (item.transferScreenshotUrl ?? '')
                                          .isNotEmpty) ...[
                                    Expanded(
                                      child: OutlinedButton(
                                        style: OutlinedButton.styleFrom(
                                          backgroundColor: Colors.white,
                                          foregroundColor: AppColors.dark,
                                          side: const BorderSide(
                                            color: AppColors.cardBorder,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 8,
                                          ),
                                        ),
                                        onPressed: () => _showScreenshotDialog(
                                          context,
                                          item,
                                        ),
                                        child: Text(
                                          'عرض الإشعار',
                                          style: GoogleFonts.cairo(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                  ],
                                  Expanded(
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.dark,
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 8,
                                        ),
                                      ),
                                      onPressed: () => _contactSupport(context),
                                      child: Text(
                                        'تواصل مع الدعم',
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
                        );
                      },
                    ),
                        ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
