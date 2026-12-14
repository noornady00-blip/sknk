import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/services/admin_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../widgets/role_guard.dart';

class AdminStatsScreen extends StatefulWidget {
  const AdminStatsScreen({super.key});

  @override
  State<AdminStatsScreen> createState() => _AdminStatsScreenState();
}

class _AdminStatsScreenState extends State<AdminStatsScreen> {
  final AdminService _adminService = AdminService();
  AdminStatistics? _stats;
  bool _isLoading = true;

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

  Future<void> _load() async {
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
          'الإحصائيات والتحليلات الشاملة',
          style: GoogleFonts.cairo(
            fontWeight: FontWeight.bold,
            fontSize: 17,
            color: AppColors.dark,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.dark))
          : RefreshIndicator(
              color: AppColors.dark,
              onRefresh: _load,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Overview Metric Tiles (Match 26-admin-stats.png)
                    Text(
                      'نظرة عامة على النشاط',
                      style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.dark),
                    ),
                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Expanded(
                          child: _buildMetricTile(
                            title: 'طلبات حجز السكن',
                            value: '${_stats?.totalViewings ?? 0}',
                            icon: Icons.calendar_today_rounded,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildMetricTile(
                            title: 'عقود الإيجار الموثقة',
                            value: '${_stats?.totalContracts ?? 0}',
                            icon: Icons.assignment_turned_in_rounded,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _buildMetricTile(
                            title: 'إجمالي المعاملات',
                            value: '${_stats?.totalFinancialVolume.toInt() ?? 0} ج.م',
                            icon: Icons.monetization_on_rounded,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildMetricTile(
                            title: 'عمولات سكنك',
                            value: '${_stats?.totalCommissionsCollected.toInt() ?? 0} ج.م',
                            icon: Icons.account_balance_wallet_rounded,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),

                    // University Housing Distribution
                    Text(
                      'توزيع العقارات على الجامعات الأكثر طلباً',
                      style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.dark),
                    ),
                    const SizedBox(height: 10),

                    if (_stats == null || _stats!.universityDistribution.isEmpty)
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
                            'لا توجد عقارات مسجلة حالياً لعرض التوزيع الجغرافي',
                            style: GoogleFonts.cairo(fontSize: 12.5, color: AppColors.textMuted),
                          ),
                        ),
                      )
                    else
                      ..._stats!.universityDistribution.entries.map((entry) {
                        final total = _stats!.totalProperties > 0 ? _stats!.totalProperties : 1;
                        final pct = (entry.value / total).clamp(0.0, 1.0);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _buildProgressCard(
                            label: entry.key,
                            count: '${entry.value} وحدة',
                            percentage: pct,
                          ),
                        );
                      }),

                    const SizedBox(height: 22),

                    // Accommodation Types
                    Text(
                      'أنواع السكن الطلابي المعروض',
                      style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.dark),
                    ),
                    const SizedBox(height: 10),

                    if (_stats == null || _stats!.housingTypeDistribution.isEmpty)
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
                            'لا توجد بيانات متاحة حالياً',
                            style: GoogleFonts.cairo(fontSize: 12.5, color: AppColors.textMuted),
                          ),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.cardSoft,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Column(
                          children: _stats!.housingTypeDistribution.entries.map((entry) {
                            final total = _stats!.totalProperties > 0 ? _stats!.totalProperties : 1;
                            final pct = ((entry.value / total) * 100).toInt();
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(entry.key, style: GoogleFonts.cairo(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.dark)),
                                  Text('$pct% (${entry.value})', style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.dark)),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
      ),
    );
  }

  Widget _buildMetricTile({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.dark),
          const SizedBox(height: 6),
          Text(
            value,
            style: GoogleFonts.cairo(fontSize: 17, fontWeight: FontWeight.w900, color: AppColors.dark),
          ),
          Text(
            title,
            style: GoogleFonts.cairo(fontSize: 11, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard({
    required String label,
    required String count,
    required double percentage,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.dark)),
              Text(count, style: GoogleFonts.cairo(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.textMuted)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: percentage,
              minHeight: 8,
              backgroundColor: Colors.white,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.dark),
            ),
          ),
        ],
      ),
    );
  }
}
