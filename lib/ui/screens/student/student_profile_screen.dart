import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/property_provider.dart';
import '../../../providers/viewing_provider.dart';
import '../../widgets/delete_account_dialog.dart';
import '../../widgets/profile_photo_picker_sheet.dart';
import '../../widgets/sknk_user_avatar.dart';
import '../admin/admin_dashboard_screen.dart';
import '../auth/complete_student_profile_screen.dart';
import '../auth/login_screen.dart';
import 'student_bookings_screen.dart';

class StudentProfileScreen extends StatefulWidget {
  const StudentProfileScreen({super.key});

  @override
  State<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> {
  bool _isUploadingPhoto = false;

  void _contactSupport(BuildContext context) async {
    final uri = Uri.parse(
      'https://wa.me/201037864619?text=مرحباً، أود الاستفسار بخصوص منصة سكنك',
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

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'حسابي',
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
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          child: user == null
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 28,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.cardSoft,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 76,
                            height: 76,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.person_outline_rounded,
                              size: 40,
                              color: AppColors.dark,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'أنت تتصفح كزائر الآن',
                            style: GoogleFonts.cairo(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.dark,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'سجّل الدخول أو أنشئ حساباً جديداً لتتمكن من حجز السكن، متابعة طلباتك، وحفظ مفضلتك.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.cairo(
                              fontSize: 12.5,
                              color: AppColors.textMuted,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 18),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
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
                              ),
                              child: Text(
                                'تسجيل الدخول / إنشاء حساب',
                                style: GoogleFonts.cairo(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    _buildMenuCard([
                      _buildMenuItem(
                        icon: Icons.support_agent_outlined,
                        title: 'المساعدة والدعم الفني',
                        subtitle: 'تواصل مباشر عبر واتساب',
                        onTap: () => _contactSupport(context),
                      ),
                    ]),
                    const SizedBox(height: 18),
                    Center(
                      child: Text(
                        'سكنك - الإصدار 1.0.5',
                        style: GoogleFonts.cairo(
                          fontSize: 11,
                          color: AppColors.textPlaceholder,
                        ),
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Clean Profile Summary Card
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 20,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.cardSoft,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Column(
                        children: [
                          SknkUserAvatar(
                            imageUrl: user.profileImageUrl,
                            userName: user.name,
                            radius: 46,
                            isUploading: _isUploadingPhoto,
                            onEditTap: () => showProfilePhotoPickerSheet(
                              context,
                              onLoadingChanged: (val) {
                                if (mounted) {
                                  setState(() => _isUploadingPhoto = val);
                                }
                              },
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            user.name,
                            style: GoogleFonts.cairo(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.dark,
                            ),
                          ),
                          if (user.email.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              user.email,
                              style: GoogleFonts.cairo(
                                fontSize: 12.5,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.lime,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.verified_rounded,
                                  size: 14,
                                  color: AppColors.dark,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  'طالب موثق بالمنصة',
                                  style: GoogleFonts.cairo(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.dark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (user.university != null ||
                              user.phoneNumber.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            const Divider(
                              height: 1,
                              color: AppColors.cardBorder,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildInfoChip(
                                    icon: Icons.school_outlined,
                                    label: 'الجامعة',
                                    value: user.university ?? 'غير محددة',
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _buildInfoChip(
                                    icon: Icons.phone_outlined,
                                    label: 'رقم الهاتف',
                                    value: user.phoneNumber.isNotEmpty
                                        ? user.phoneNumber
                                        : 'غير مضاف',
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    _buildSectionTitle('إدارة الحساب'),
                    const SizedBox(height: 8),
                    _buildMenuCard([
                      _buildMenuItem(
                        icon: Icons.camera_alt_outlined,
                        title: 'تغيير الصورة الشخصية',
                        subtitle: 'اختيار من المعرض أو الكاميرا',
                        onTap: () => showProfilePhotoPickerSheet(
                          context,
                          onLoadingChanged: (val) {
                            if (mounted) {
                              setState(() => _isUploadingPhoto = val);
                            }
                          },
                        ),
                      ),
                      _buildDivider(),
                      _buildMenuItem(
                        icon: Icons.person_outline_rounded,
                        title: 'تعديل البيانات الشخصية والجامعية',
                        subtitle: 'الاسم، الجامعة، الكلية، ورقم الهاتف',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  const CompleteStudentProfileScreen(),
                            ),
                          );
                        },
                      ),
                    ]),

                    const SizedBox(height: 18),

                    _buildSectionTitle('النشاط والدعم'),
                    const SizedBox(height: 8),
                    _buildMenuCard([
                      if (user.isAdmin) ...[
                        _buildMenuItem(
                          icon: Icons.admin_panel_settings_rounded,
                          title: 'لوحة تحكم الإدارة العليا',
                          subtitle: 'إدارة المستخدمين والعقارات والمالية',
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const AdminDashboardScreen(),
                              ),
                            );
                          },
                        ),
                        _buildDivider(),
                      ],
                      _buildMenuItem(
                        icon: Icons.bookmark_added_outlined,
                        title: 'حجوزات السكن والمدفوعات',
                        subtitle: 'متابعة طلبات المعاينة والعربون',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const StudentBookingsScreen(),
                            ),
                          );
                        },
                      ),
                      _buildDivider(),
                      _buildMenuItem(
                        icon: Icons.support_agent_outlined,
                        title: 'المساعدة والدعم الفني',
                        subtitle: 'تواصل مباشر عبر واتساب',
                        onTap: () => _contactSupport(context),
                      ),
                    ]),

                    const SizedBox(height: 18),

                    // Separate Logout Card
                    InkWell(
                      onTap: () async {
                        final propProvider = Provider.of<PropertyProvider?>(
                          context,
                          listen: false,
                        );
                        final viewingProvider = Provider.of<ViewingProvider?>(
                          context,
                          listen: false,
                        );
                        await auth.signOut();
                        viewingProvider?.clear();
                        await propProvider?.refreshForUser(null);
                        if (context.mounted) {
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (_) => const LoginScreen(),
                            ),
                            (route) => false,
                          );
                        }
                      },
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF1F2),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFFECDD3)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.logout_rounded,
                              color: Color(0xFFE11D48),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'تسجيل الخروج',
                              style: GoogleFonts.cairo(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFFE11D48),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Delete Account Button
                    Center(
                      child: TextButton.icon(
                        onPressed: auth.isLoading
                            ? null
                            : () => showDeleteAccountDialog(context),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                          color: Color(0xFFE11D48),
                        ),
                        label: Text(
                          'حذف الحساب نهائياً',
                          style: GoogleFonts.cairo(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFE11D48),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),
                    Center(
                      child: Text(
                        'سكنك - الإصدار 1.0.5',
                        style: GoogleFonts.cairo(
                          fontSize: 11,
                          color: AppColors.textPlaceholder,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildInfoChip({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.dark),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.cairo(
                    fontSize: 10,
                    color: AppColors.textMuted,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.cairo(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.dark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        title,
        style: GoogleFonts.cairo(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: AppColors.textMuted,
        ),
      ),
    );
  }

  Widget _buildMenuCard(List<Widget> children) {
    return Material(
      color: AppColors.cardSoft,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Icon(icon, color: AppColors.dark, size: 19),
      ),
      title: Text(
        title,
        style: GoogleFonts.cairo(
          fontSize: 13.5,
          fontWeight: FontWeight.bold,
          color: AppColors.dark,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.cairo(fontSize: 11, color: AppColors.textMuted),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios_rounded,
        size: 14,
        color: AppColors.textPlaceholder,
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(
      height: 1,
      indent: 16,
      endIndent: 16,
      color: AppColors.cardBorder,
    );
  }
}
