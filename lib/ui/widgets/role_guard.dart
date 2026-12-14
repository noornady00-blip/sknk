import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/models/user_model.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../screens/admin/admin_dashboard_screen.dart';
import '../screens/auth/choose_role_screen.dart';
import '../screens/auth/complete_owner_profile_screen.dart';
import '../screens/auth/complete_student_profile_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/owner/owner_main_navigation.dart';
import '../screens/student/student_main_navigation.dart';

/// Strict role-based access levels across Sknk.
enum RoleAccess {
  /// Accessible to browsing guests, verified/active students, and Admin preview.
  /// Owners are blocked and redirected to their Owner portal.
  studentOrGuest,

  /// Accessible strictly to signed-in Students (or Admin preview).
  studentOnly,

  /// Accessible strictly to signed-in Owners (or Admin preview).
  ownerOnly,

  /// Accessible strictly to Admin accounts.
  adminOnly,

  /// Onboarding completion for Students (null role, student, or admin).
  studentProfileSetup,

  /// Onboarding completion for Owners (null role, owner, or admin).
  ownerProfileSetup,
}

class RoleRouter {
  /// Returns whether [user] is permitted to enter a screen guarded by [access].
  static bool canAccess(UserModel? user, RoleAccess access) {
    switch (access) {
      case RoleAccess.studentOrGuest:
        return user == null || user.isStudent || user.isAdmin;
      case RoleAccess.studentOnly:
        return user != null && (user.isStudent || user.isAdmin);
      case RoleAccess.ownerOnly:
        return user != null && (user.isOwner || user.isAdmin);
      case RoleAccess.adminOnly:
        return user != null && user.isAdmin;
      case RoleAccess.studentProfileSetup:
        if (user == null) return false;
        return user.isAdmin ||
            user.isStudent ||
            user.role == null ||
            user.role!.isEmpty;
      case RoleAccess.ownerProfileSetup:
        if (user == null) return false;
        return user.isAdmin ||
            user.isOwner ||
            user.role == null ||
            user.role!.isEmpty;
    }
  }

  /// Resolves the single authoritative home screen for [user].
  static Widget homeForUser(UserModel? user) {
    if (user == null) return const LoginScreen();
    if (user.isAdmin) return const AdminDashboardScreen();
    if (user.role == null || user.role!.isEmpty) {
      return const ChooseRoleScreen();
    }
    if (!user.profileCompleted) {
      if (user.isStudent) return const CompleteStudentProfileScreen();
      if (user.isOwner) return const CompleteOwnerProfileScreen();
      return const ChooseRoleScreen();
    }
    if (user.isStudent) return const StudentMainNavigation();
    if (user.isOwner) return const OwnerMainNavigation();
    return const ChooseRoleScreen();
  }

  static String deniedMessage(RoleAccess access, UserModel? user) {
    if (user == null) {
      return 'يرجى تسجيل الدخول بالحساب المناسب للوصول إلى هذا القسم.';
    }
    switch (access) {
      case RoleAccess.adminOnly:
        return 'هذا القسم مخصص لإدارة منصة سكنك فقط.';
      case RoleAccess.ownerOnly:
      case RoleAccess.ownerProfileSetup:
        return 'هذا القسم مخصص لحسابات الملاك فقط.';
      case RoleAccess.studentOrGuest:
      case RoleAccess.studentOnly:
      case RoleAccess.studentProfileSetup:
        return 'هذا القسم مخصص لحسابات الطلاب فقط.';
    }
  }
}

/// Enforces strict client-side role isolation ("كل واحد يدخل مكانه فقط").
/// When an unauthorized user reaches a protected route, [child] is never built
/// and the user is automatically redirected to their designated portal.
class RoleGuard extends StatefulWidget {
  final RoleAccess access;
  final Widget child;
  final bool autoRedirect;

  const RoleGuard({
    super.key,
    required this.access,
    required this.child,
    this.autoRedirect = true,
  });

  @override
  State<RoleGuard> createState() => _RoleGuardState();
}

class _RoleGuardState extends State<RoleGuard> {
  bool _redirectScheduled = false;

  void _redirectToAllowedHome(UserModel? user) {
    if (!mounted) return;
    final target = RoleRouter.homeForUser(user);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => target),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.currentUser;

    if (RoleRouter.canAccess(user, widget.access)) {
      _redirectScheduled = false;
      return widget.child;
    }

    if (widget.autoRedirect && !_redirectScheduled) {
      _redirectScheduled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _redirectToAllowedHome(user);
      });
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFF1F2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.lock_outline_rounded,
                    color: Color(0xFFE11D48),
                    size: 34,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'غير مصرح بالدخول لهذا القسم',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.cairo(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.dark,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  RoleRouter.deniedMessage(widget.access, user),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.cairo(
                    fontSize: 13,
                    color: AppColors.textMuted,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => _redirectToAllowedHome(user),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.dark,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: Text(
                    user == null ? 'تسجيل الدخول' : 'الانتقال إلى قسمك',
                    style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
