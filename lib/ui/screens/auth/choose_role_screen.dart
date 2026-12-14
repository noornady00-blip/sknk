import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/page_transitions.dart';
import '../../../providers/auth_provider.dart';
import '../../widgets/role_guard.dart';
import 'complete_owner_profile_screen.dart';
import 'complete_student_profile_screen.dart';
import 'login_screen.dart';

class ChooseRoleScreen extends StatefulWidget {
  const ChooseRoleScreen({super.key});

  @override
  State<ChooseRoleScreen> createState() => _ChooseRoleScreenState();
}

class _ChooseRoleScreenState extends State<ChooseRoleScreen> {
  String? _selectedRole;
  bool _redirectScheduled = false;

  void _onContinue() async {
    if (_selectedRole == null) return;

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final ok = await auth.selectRole(_selectedRole!);

    if (!mounted) return;

    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            auth.errorMessage ?? 'لا يمكن تغيير نوع الحساب بعد اختياره',
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final target = _selectedRole == 'student'
        ? const CompleteStudentProfileScreen()
        : const CompleteOwnerProfileScreen();

    Navigator.of(context).pushReplacement(
      SknkPageRoute(page: target),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.currentUser;

    // Enforce strict role lock: guests go to Login, already-roled/completed
    // accounts go straight to their designated portal and cannot switch roles.
    if (user == null ||
        user.isAdmin ||
        user.profileCompleted ||
        (user.role != null && user.role!.isNotEmpty)) {
      if (!_redirectScheduled) {
        _redirectScheduled = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          Navigator.of(context).pushAndRemoveUntil(
            SknkPageRoute(page: RoleRouter.homeForUser(user)),
            (route) => false,
          );
        });
      }
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator(color: AppColors.dark)),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 30),

              // Heading (matching 04-choose-role.png)
              Text(
                'ما صفة حسابك؟',
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: AppColors.dark,
                ),
              ),
              const SizedBox(height: 8),

              // Subtitle
              Text(
                'اختر نوع الحساب لتعبئة بياناته',
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 36),

              // Student Card
              _buildRoleOption(
                roleKey: 'student',
                title: 'أنا طالب مغترب',
                subtitle: 'ابحث عن سكن، استعرض الشقق، واحجز سكنك واسدد العربون بأمان.',
                icon: Icons.school_outlined,
              ),
              const SizedBox(height: 18),

              // Owner Card
              _buildRoleOption(
                roleKey: 'owner',
                title: 'أنا مالك عقار / سكن طلابي',
                subtitle: 'انشر وحداتك وغرفك، تابع طلبات الحجز، وحصّل إيجاراتك.',
                icon: Icons.apartment_rounded,
              ),

              const Spacer(),

              // Bottom Actions (matching 04-choose-role.png)
              Row(
                children: [
                  // Continue Button on Left
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _selectedRole != null ? _onContinue : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _selectedRole != null
                              ? AppColors.dark
                              : const Color(0xFF9B96A8),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        child: Text(
                          'متابعة',
                          style: GoogleFonts.cairo(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Back Button on Right
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: OutlinedButton(
                        onPressed: () {
                          if (Navigator.of(context).canPop()) {
                            Navigator.of(context).pop();
                          } else {
                            Navigator.of(context).pushReplacement(
                              SknkPageRoute(page: const LoginScreen()),
                            );
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.dark,
                          side: const BorderSide(color: Color(0xFFEAE6F2)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        child: Text(
                          'رجوع',
                          style: GoogleFonts.cairo(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.dark,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoleOption({
    required String roleKey,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final isSelected = _selectedRole == roleKey;

    return GestureDetector(
      onTap: () {
        setState(() => _selectedRole = roleKey);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        decoration: BoxDecoration(
          color: AppColors.lavenderLight,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? AppColors.dark : Colors.transparent,
            width: 1.6,
          ),
        ),
        child: Row(
          children: [
            // Radio circle on the left
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.dark : const Color(0xFFD3CEE0),
                  width: 2,
                ),
                color: isSelected ? AppColors.dark : Colors.transparent,
              ),
              child: isSelected
                  ? const Center(
                      child: Icon(Icons.check, size: 14, color: Colors.white),
                    )
                  : null,
            ),
            const SizedBox(width: 16),

            // Text info in center
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.right,
                    style: GoogleFonts.cairo(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.dark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    textAlign: TextAlign.right,
                    style: GoogleFonts.cairo(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),

            // Icon on the right in circular white card
            Container(
              width: 50,
              height: 50,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 26,
                color: AppColors.dark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
