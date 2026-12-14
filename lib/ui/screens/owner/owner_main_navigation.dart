import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/property_provider.dart';
import '../../../providers/viewing_provider.dart';
import '../../widgets/role_guard.dart';
import 'my_properties_screen.dart';
import 'owner_commissions_screen.dart';
import 'owner_profile_screen.dart';
import 'owner_requests_screen.dart';

class OwnerMainNavigation extends StatefulWidget {
  final int initialIndex;

  const OwnerMainNavigation({super.key, this.initialIndex = 0});

  @override
  State<OwnerMainNavigation> createState() => _OwnerMainNavigationState();
}

class _OwnerMainNavigationState extends State<OwnerMainNavigation> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
      if (!RoleRouter.canAccess(user, RoleAccess.ownerOnly)) return;
      final propProvider =
          Provider.of<PropertyProvider?>(context, listen: false);
      propProvider?.refreshForUser(user);
      if (user != null) {
        final viewingProvider =
            Provider.of<ViewingProvider?>(context, listen: false);
        viewingProvider?.fetchViewings(user.uid, true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      const MyPropertiesScreen(),
      const OwnerRequestsScreen(),
      const OwnerCommissionsScreen(),
      const OwnerProfileScreen(),
    ];

    return RoleGuard(
      access: RoleAccess.ownerOnly,
      child: Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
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
                icon: Icons.home_work_rounded,
                unselectedIcon: Icons.home_work_outlined,
                label: 'وحداتي',
              ),
              _buildNavItem(
                index: 1,
                icon: Icons.mark_email_unread_rounded,
                unselectedIcon: Icons.mark_email_unread_outlined,
                label: 'طلبات الحجز',
              ),
              _buildNavItem(
                index: 2,
                icon: Icons.account_balance_wallet_rounded,
                unselectedIcon: Icons.account_balance_wallet_outlined,
                label: 'العمولات',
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
