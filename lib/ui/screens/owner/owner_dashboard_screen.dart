import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/property_provider.dart';
import '../../../providers/viewing_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/role_guard.dart';
import '../../widgets/status_badge.dart';
import 'add_property_screen.dart';

class OwnerDashboardScreen extends StatelessWidget {
  final VoidCallback onOpenProperties;
  final VoidCallback onOpenRequests;

  const OwnerDashboardScreen({
    super.key,
    required this.onOpenProperties,
    required this.onOpenRequests,
  });

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final propProvider = Provider.of<PropertyProvider>(context);
    final viewingProvider = Provider.of<ViewingProvider>(context);
    final user = auth.currentUser;

    final totalProperties =
        propProvider.getPropertiesForOwner(user?.uid ?? '').length;
    final totalRequests = viewingProvider.viewings.length;
    final acceptedRequests = viewingProvider.viewings
        .where((v) => v.status == 'accepted')
        .length;

    return RoleGuard(
      access: RoleAccess.ownerOnly,
      child: Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'لوحة تحكم المالك',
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
              // Top Lime Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.lime,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'أهلاً بك، ${user?.name ?? 'المالك'} 👋',
                          style: GoogleFonts.cairo(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: AppColors.dark,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.dark,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'مالك موثق',
                            style: GoogleFonts.cairo(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'تابع طلبات الطلاب وحجوزات السكن والتحويلات بسهولة وموثوقية',
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        color: AppColors.dark.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // KPI Stats Row (3 Cards)
              Row(
                children: [
                  Expanded(
                    child: _buildKpiCard(
                      icon: Icons.holiday_village_outlined,
                      title: 'إجمالي الإعلانات',
                      value: '$totalProperties',
                      onTap: onOpenProperties,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildKpiCard(
                      icon: Icons.mark_email_unread_outlined,
                      title: 'طلبات الحجز',
                      value: '$totalRequests',
                      onTap: onOpenRequests,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildKpiCard(
                      icon: Icons.event_available_outlined,
                      title: 'الحجوزات المؤكدة',
                      value: '$acceptedRequests',
                      onTap: onOpenRequests,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // Button: + إضافة وحدة سكنية
              CustomButton(
                text: '+ إضافة وحدة سكنية جديدة',
                isLime: true,
                icon: Icons.add_home_rounded,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const AddPropertyScreen(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 20),

              // Section: Latest Student Requests
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'أحدث طلبات حجز السكن',
                    style: GoogleFonts.cairo(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.dark,
                    ),
                  ),
                  TextButton(
                    onPressed: onOpenRequests,
                    child: Text(
                      'عرض الكل',
                      style: GoogleFonts.cairo(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.dark,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              if (viewingProvider.viewings.isEmpty)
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
                      'لا توجد طلبات واردة حالياً من الطلاب',
                      style: GoogleFonts.cairo(color: AppColors.textMuted),
                    ),
                  ),
                )
              else
                ...viewingProvider.viewings.take(3).map((v) {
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
                              v.propertyTitle,
                              style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.dark),
                            ),
                            Text(
                              'الطالب: ${v.studentName} (${v.date})',
                              style: GoogleFonts.cairo(fontSize: 11, color: AppColors.textMuted),
                            ),
                          ],
                        ),
                        StatusBadge(status: v.status),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildKpiCard({
    required IconData icon,
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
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
              style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.dark),
            ),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.cairo(fontSize: 9.5, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
