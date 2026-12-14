import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/services/admin_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/property_provider.dart';
import '../../../providers/viewing_provider.dart';
import '../../widgets/role_guard.dart';
import '../auth/login_screen.dart';
import '../owner/owner_main_navigation.dart';
import '../student/student_main_navigation.dart';
import 'admin_add_admin_screen.dart';
import 'admin_finance_screen.dart';
import 'admin_owners_screen.dart';
import 'admin_properties_screen.dart';
import 'admin_stats_screen.dart';
import 'admin_students_screen.dart';
import 'admin_viewings_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final AdminService _adminService = AdminService();
  AdminStatistics? _stats;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
    if (RoleRouter.canAccess(user, RoleAccess.adminOnly)) {
      _loadStats();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Provider.of<PropertyProvider?>(context, listen: false)
            ?.init(isAdmin: true);
      });
    } else {
      _isLoading = false;
    }
  }

  Future<void> _loadStats() async {
    setState(() => _isLoading = true);
    final stats = await _adminService.fetchStatistics();
    if (mounted) {
      setState(() {
        _stats = stats;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.currentUser;
    final adminEmail = user?.email ?? '';
    final adminName =
        (user?.name.isNotEmpty ?? false) ? user!.name : 'مدير النظام';

    return RoleGuard(
      access: RoleAccess.adminOnly,
      child: Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Navigator.of(context).canPop()
            ? IconButton(
                icon: const Icon(Icons.arrow_forward_ios, color: AppColors.dark, size: 18),
                onPressed: () => Navigator.of(context).pop(),
              )
            : null,
        title: Text(
          'لوحة الإدارة العليا',
          style: GoogleFonts.cairo(
            fontWeight: FontWeight.bold,
            fontSize: 17,
            color: AppColors.dark,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.dark),
            tooltip: 'تحديث البيانات',
            onPressed: _loadStats,
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Color(0xFFE11D48)),
            tooltip: 'تسجيل الخروج',
            onPressed: () async {
              final propProvider =
                  Provider.of<PropertyProvider?>(context, listen: false);
              final viewingProvider =
                  Provider.of<ViewingProvider?>(context, listen: false);
              await auth.signOut();
              viewingProvider?.clear();
              await propProvider?.refreshForUser(null);
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.dark,
          onRefresh: _loadStats,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Lime Banner (Match 20-admin-dashboard.png)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.lime,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: const BoxDecoration(
                          color: AppColors.dark,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.admin_panel_settings_rounded,
                          color: AppColors.lime,
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  adminName,
                                  style: GoogleFonts.cairo(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.dark,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.dark,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    'Super Admin',
                                    style: GoogleFonts.cairo(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              adminEmail,
                              style: GoogleFonts.cairo(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.dark.withValues(alpha: 0.8),
                              ),
                            ),
                            Text(
                              'إدارة قاعدة بيانات سكنك والتحقق من الهويات والمدفوعات',
                              style: GoogleFonts.cairo(
                                fontSize: 11,
                                color: AppColors.dark.withValues(alpha: 0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // KPI Summary Tiles (2x2 Grid)
                Text(
                  'المؤشرات العامة للنظام (Live KPIs)',
                  style: GoogleFonts.cairo(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.dark,
                  ),
                ),
                const SizedBox(height: 10),

                if (_isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: CircularProgressIndicator(color: AppColors.dark),
                    ),
                  )
                else
                  Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _buildKpiCard(
                              title: 'إجمالي الطلبة',
                              value: '${_stats?.totalStudents ?? 0}',
                              subtitle: 'حسابات حقيقية مسجلة',
                              icon: Icons.school_rounded,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildKpiCard(
                              title: 'إجمالي الملاك',
                              value: '${_stats?.totalOwners ?? 0}',
                              subtitle: 'ملاك معتمدين',
                              icon: Icons.real_estate_agent_rounded,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _buildKpiCard(
                              title: 'الوحدات المعروضة',
                              value: '${_stats?.totalProperties ?? 0}',
                              subtitle: 'نشطة ومتاحة للحجز',
                              icon: Icons.apartment_rounded,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildKpiCard(
                              title: 'أمانات الحجز المعلقة',
                              value: '${_stats?.pendingEscrowTotal.toInt() ?? 0} ج.م',
                              subtitle: 'محفوظة في فودافون كاش',
                              icon: Icons.account_balance_wallet_rounded,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                const SizedBox(height: 22),

                // Management Sections List
                Text(
                  'أقسام الإدارة والتحكم',
                  style: GoogleFonts.cairo(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.dark,
                  ),
                ),
                const SizedBox(height: 10),

                _buildActionCard(
                  icon: Icons.people_outline_rounded,
                  title: 'إدارة مستخدمي الطلبة (فحص الكارنيه)',
                  subtitle: 'مراجعة بيانات الطلاب، توثيق الكارنيه الجامعي، والتواصل المباشر',
                  badgeText: '${_stats?.totalStudents ?? 0} طالب',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AdminStudentsScreen()),
                    );
                  },
                ),
                const SizedBox(height: 10),

                _buildActionCard(
                  icon: Icons.home_work_outlined,
                  title: 'إدارة الملاك والعقارات (توثيق الملاك)',
                  subtitle: 'اعتماد الملاك الموثقين، فحص إثباتات الملكية، ومراجعة الشقق',
                  badgeText: '${_stats?.totalOwners ?? 0} مالك',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AdminOwnersScreen()),
                    );
                  },
                ),
                const SizedBox(height: 10),

                _buildActionCard(
                  icon: Icons.apartment_rounded,
                  title: 'إدارة الشقق، النسب الفردية، وإيصالات النشر',
                  subtitle: 'تحديد نسبة كل شقة، تفعيل الرفع المجاني، وفحص إسكرين المالك',
                  badgeText: '${_stats?.totalProperties ?? 0} شقة',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AdminPropertiesScreen()),
                    );
                  },
                ),
                const SizedBox(height: 10),

                _buildActionCard(
                  icon: Icons.receipt_long_outlined,
                  title: 'مراجعة الحجوزات وإيصالات التحويل',
                  subtitle: 'فحص سكرين شوت فودافون كاش، اعتماد الحجز، أو استرداد العربون',
                  badgeText: '${_stats?.pendingViewings ?? 0} بانتظار المراجعة',
                  badgeIsAmber: (_stats?.pendingViewings ?? 0) > 0,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AdminViewingsScreen()),
                    );
                  },
                ),
                const SizedBox(height: 10),

                _buildActionCard(
                  icon: Icons.monetization_on_outlined,
                  title: 'إدارة المالية والعمولات وتعديل النسب',
                  subtitle: 'تعديل نسب عمولة المالك والطالب، ومتابعة التحصيلات',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AdminFinanceScreen()),
                    );
                  },
                ),
                const SizedBox(height: 10),

                _buildActionCard(
                  icon: Icons.bar_chart_rounded,
                  title: 'الإحصائيات والتحليلات الشاملة',
                  subtitle: 'توزيع العقارات على الجامعات، أنواع السكن، والتقارير العامة',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AdminStatsScreen()),
                    );
                  },
                ),
                const SizedBox(height: 10),

                _buildActionCard(
                  icon: Icons.person_add_alt_1_outlined,
                  title: 'إضافة مسؤول جديد (Add Admin)',
                  subtitle: 'إضافة حساب أدمن جديد بصلاحيات إدارة النظام',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AdminAddAdminScreen()),
                    );
                  },
                ),
                const SizedBox(height: 16),

                // View Mode Switchers
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.cardSoft,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'معاينة الواجهات كأحد المستخدمين',
                        style: GoogleFonts.cairo(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.dark,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.dark,
                                side: const BorderSide(color: AppColors.cardBorder),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => const StudentMainNavigation()),
                                );
                              },
                              child: Text('معاينة كطالب', style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.bold)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.dark,
                                side: const BorderSide(color: AppColors.cardBorder),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => const OwnerMainNavigation()),
                                );
                              },
                              child: Text('معاينة كمالك', style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
  }) {
    return Container(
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
              Text(
                title,
                style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted),
              ),
              Icon(icon, size: 18, color: AppColors.dark),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: GoogleFonts.cairo(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: AppColors.dark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: GoogleFonts.cairo(fontSize: 10.5, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    String? badgeText,
    bool badgeIsAmber = false,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.cardSoft,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.dark, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: GoogleFonts.cairo(
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.dark,
                          ),
                        ),
                      ),
                      if (badgeText != null) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: badgeIsAmber ? const Color(0xFFFEF3C7) : AppColors.lime,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            badgeText,
                            style: GoogleFonts.cairo(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: badgeIsAmber ? const Color(0xFF92400E) : AppColors.dark,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.cairo(fontSize: 11, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.arrow_back_ios_new, size: 12, color: AppColors.textPlaceholder),
          ],
        ),
      ),
    );
  }
}
