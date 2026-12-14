import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/property_provider.dart';
import '../../../providers/viewing_provider.dart';
import '../../widgets/role_guard.dart';
import 'favorites_screen.dart';
import 'student_bookings_screen.dart';
import 'student_home_screen.dart';
import 'student_profile_screen.dart';

class StudentMainNavigation extends StatefulWidget {
  final int initialIndex;

  const StudentMainNavigation({super.key, this.initialIndex = 0});

  @override
  State<StudentMainNavigation> createState() => _StudentMainNavigationState();
}

class _StudentMainNavigationState extends State<StudentMainNavigation> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
      if (!RoleRouter.canAccess(user, RoleAccess.studentOrGuest)) return;
      final propProvider =
          Provider.of<PropertyProvider?>(context, listen: false);
      propProvider?.refreshForUser(user);
      if (user != null) {
        final viewingProvider =
            Provider.of<ViewingProvider?>(context, listen: false);
        viewingProvider?.fetchViewings(user.uid, false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      StudentHomeScreen(
        onOpenFavorites: () => setState(() => _currentIndex = 2),
        onOpenChat: () => setState(() => _currentIndex = 1),
      ),
      const StudentBookingsScreen(),
      FavoritesScreen(
        onExplore: () => setState(() => _currentIndex = 0),
      ),
      const StudentProfileScreen(),
    ];

    return RoleGuard(
      access: RoleAccess.studentOrGuest,
      child: Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.cardBorder, width: 1.0)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: SafeArea(
          top: false,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                index: 0,
                icon: Icons.home_rounded,
                unselectedIcon: Icons.home_outlined,
                label: 'الرئيسية',
              ),
              _buildNavItem(
                index: 1,
                icon: Icons.bookmark_rounded,
                unselectedIcon: Icons.bookmark_border_rounded,
                label: 'حجوزاتي',
              ),
              _buildNavItem(
                index: 2,
                icon: Icons.favorite_rounded,
                unselectedIcon: Icons.favorite_border_rounded,
                label: 'المفضلة',
              ),
              _buildNavItem(
                index: 3,
                icon: Icons.person_rounded,
                unselectedIcon: Icons.person_outline_rounded,
                label: 'حسابي',
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required IconData unselectedIcon,
    required String label,
  }) {
    final isSelected = _currentIndex == index;

    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.lime : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              isSelected ? icon : unselectedIcon,
              color: isSelected ? AppColors.dark : AppColors.textMuted,
              size: 22,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: GoogleFonts.cairo(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
              color: isSelected ? AppColors.dark : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
