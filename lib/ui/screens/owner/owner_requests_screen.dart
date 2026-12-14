import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/viewing_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/role_guard.dart';
import '../../widgets/status_badge.dart';

class OwnerRequestsScreen extends StatefulWidget {
  const OwnerRequestsScreen({super.key});

  @override
  State<OwnerRequestsScreen> createState() => _OwnerRequestsScreenState();
}

class _OwnerRequestsScreenState extends State<OwnerRequestsScreen> {
  String _selectedFilter = 'الكل';

  final List<String> _filters = [
    'الكل',
    'قيد المراجعة',
    'حجوزات مؤكدة',
    'مرفوضة',
  ];

  static const String _sknkSupportPhone = '201037864619';

  void _contactSknkMediation(String title) async {
    final uri = Uri.parse(
      'https://wa.me/$_sknkSupportPhone?text=مرحباً إدارة سكنك، أود تنسيق موعد المعاينة لطلب حجز الوحدة ($title)',
    );
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.currentUser;
    final viewingProvider = Provider.of<ViewingProvider>(context);
    final allBookings = viewingProvider.viewings;

    final filteredBookings = allBookings.where((v) {
      if (_selectedFilter == 'قيد المراجعة') return v.status == 'pending';
      if (_selectedFilter == 'حجوزات مؤكدة') return v.status == 'accepted';
      if (_selectedFilter == 'مرفوضة') {
        return v.status == 'rejected' || v.status == 'refunded';
      }
      return true;
    }).toList();

    return RoleGuard(
      access: RoleAccess.ownerOnly,
      child: Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'طلبات حجز السكن الواردة',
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
            // Filter Pills (Match 16-owner-tab-requests.png)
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

            const SizedBox(height: 6),

            // Requests List
            Expanded(
              child: RefreshIndicator(
                color: AppColors.dark,
                onRefresh: () async {
                  if (user != null) {
                    await viewingProvider.fetchViewings(user.uid, true);
                  }
                },
                child: filteredBookings.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: const [
                          SizedBox(height: 80),
                          EmptyStateWidget(
                            title: 'لا توجد طلبات في هذا القسم',
                            subtitle:
                                'ستظهر هنا كافة طلبات حجز السكن وإشعارات السداد التي يرسلها الطلاب لوحداتك',
                          ),
                        ],
                      )
                    : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      itemCount: filteredBookings.length,
                      itemBuilder: (context, index) {
                        final item = filteredBookings[index];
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 18,
                                        backgroundColor: Colors.white,
                                        child: const Icon(
                                          Icons.person,
                                          color: AppColors.dark,
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.studentName,
                                            style: GoogleFonts.cairo(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                              color: AppColors.dark,
                                            ),
                                          ),
                                          if (item.studentUniversity != null)
                                            Text(
                                              '${item.studentUniversity} - ${item.studentFaculty ?? "عام"}',
                                              style: GoogleFonts.cairo(
                                                fontSize: 11,
                                                color: AppColors.textMuted,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  StatusBadge(status: item.status),
                                ],
                              ),
                              const SizedBox(height: 10),

                              // Property Title & Price Box
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.cardBorder,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'الوحدة: ${item.propertyTitle}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.cairo(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.dark,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'قيمة العربون: ${item.bookingPrice.toInt()} ج.م',
                                          style: GoogleFonts.cairo(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.dark,
                                          ),
                                        ),
                                        Text(
                                          'الموعد: ${item.viewingDate}',
                                          style: GoogleFonts.cairo(
                                            fontSize: 11.5,
                                            color: AppColors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),

                              // Escrow Notice for Owner
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.lavenderNotice,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: const Color(0xFFD8CCF1),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.shield_outlined,
                                      size: 14,
                                      color: Color(0xFF7C3AED),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        'سدد الطالب العربون وهو معلق بأمان لدى المنصة حتى إتمام المعاينة والاتفاق الرسمي.',
                                        style: GoogleFonts.cairo(
                                          fontSize: 11,
                                          color: const Color(0xFF4C1D95),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),

                              // Actions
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
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 8,
                                        ),
                                      ),
                                      onPressed: () => _contactSknkMediation(
                                        item.propertyTitle,
                                      ),
                                      icon: const Icon(
                                        Icons.support_agent_rounded,
                                        size: 16,
                                        color: AppColors.dark,
                                      ),
                                      label: Text(
                                        'تنسيق المعاينة عبر إدارة سكنك',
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
