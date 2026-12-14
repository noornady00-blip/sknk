import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/property_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/property_card.dart';
import 'property_details_screen.dart';
import 'search_filter_screen.dart';

class StudentHomeScreen extends StatefulWidget {
  final VoidCallback onOpenFavorites;
  final VoidCallback onOpenChat;

  const StudentHomeScreen({
    super.key,
    required this.onOpenFavorites,
    required this.onOpenChat,
  });

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> {
  String _selectedCity = 'المنيا';
  String _selectedUniFilter = 'الكل';

  final List<String> _uniFilters = [
    'الكل',
    'جامعة المنيا',
    'جامعة دراية',
    'المنيا الأهلية',
    'جامعة اللوتس',
  ];

  @override
  void initState() {
    super.initState();
    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
    if (user?.governorate == 'المنيا الجديدة') {
      _selectedCity = 'المنيا الجديدة';
    } else {
      _selectedCity = 'المنيا';
    }
  }

  void _showCitySelectorSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'اختر موقع البحث',
                  style: GoogleFonts.cairo(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.dark,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: AppColors.textMuted),
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'حدد المدينة التي تبحث فيها عن سكن طلابي',
              style: GoogleFonts.cairo(
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 16),
            _buildCityOption(
              cityName: 'المنيا',
              subtitle: 'بالقرب من مجمع كليات جامعة المنيا وحي شلبي وطه حسين',
              isSelected: _selectedCity == 'المنيا',
              onTap: () {
                setState(() => _selectedCity = 'المنيا');
                Navigator.of(ctx).pop();
              },
            ),
            const SizedBox(height: 10),
            _buildCityOption(
              cityName: 'المنيا الجديدة',
              subtitle:
                  'بالقرب من جامعة المنيا الأهلية وجامعة دراية وجامعة اللوتس والحي الثالث',
              isSelected: _selectedCity == 'المنيا الجديدة',
              onTap: () {
                setState(() => _selectedCity = 'المنيا الجديدة');
                Navigator.of(ctx).pop();
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildCityOption({
    required String cityName,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.cardSoft : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.dark : AppColors.cardBorder,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.lime : AppColors.cardSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.location_on, color: AppColors.dark, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cityName,
                    style: GoogleFonts.cairo(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.dark,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.cairo(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.dark,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.currentUser;
    final propertyProvider = Provider.of<PropertyProvider>(context);
    final allProperties = propertyProvider.properties;

    // Filter properties based on city and university filter
    final filtered = allProperties.where((p) {
      final matchesCity =
          p.governorate == _selectedCity ||
          p.city.contains(_selectedCity) ||
          p.district.contains(_selectedCity);
      final matchesUni =
          _selectedUniFilter == 'الكل' ||
          p.nearestUniversity.contains(_selectedUniFilter) ||
          (_selectedUniFilter == 'جامعة المنيا' &&
              p.nearestUniversity.contains('المنيا'));
      return matchesCity && matchesUni;
    }).toList();

    final displayProperties = filtered.isNotEmpty ? filtered : allProperties;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 16,
        title: Row(
          children: [
            // Logo
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'assets/images/logo.jpg',
                height: 34,
                width: 34,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(
                    color: AppColors.dark,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.home, color: AppColors.lime, size: 18),
                ),
              ),
            ),
            const SizedBox(width: 10),
            // Greeting & City
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    user != null
                        ? 'مرحباً، ${user.name.split(' ').first} 👋'
                        : 'أهلاً بك في سكنك',
                    style: GoogleFonts.cairo(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.dark,
                    ),
                  ),
                  GestureDetector(
                    onTap: _showCitySelectorSheet,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 12,
                          color: Color(0xFF7C3AED),
                        ),
                        const SizedBox(width: 3),
                        Text(
                          _selectedCity,
                          style: GoogleFonts.cairo(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF7C3AED),
                          ),
                        ),
                        const Icon(
                          Icons.keyboard_arrow_down,
                          size: 14,
                          color: Color(0xFF7C3AED),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: RefreshIndicator(
        color: AppColors.dark,
        onRefresh: () => propertyProvider.init(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search Input Bar (Match 07-student-tab-home.png)
              GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const SearchFilterScreen(),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.cardSoft,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.cardBorder, width: 1.0),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.search,
                        color: AppColors.textMuted,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'ابحث بالجامعة، الكلية، أو الحي...',
                          style: GoogleFonts.cairo(
                            fontSize: 13,
                            color: AppColors.textPlaceholder,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: const Icon(
                          Icons.tune_rounded,
                          size: 16,
                          color: AppColors.dark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Hero Lime Banner (Match 07-student-tab-home.png)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.lime,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ابحث عن سكنك واطلب المعاينة',
                            style: GoogleFonts.cairo(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: AppColors.dark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'سكن طلابي موثق بالقرب من جامعتك مع إمكانية استرداد العربون بأمان كامل.',
                            style: GoogleFonts.cairo(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.dark.withValues(alpha: 0.85),
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: AppColors.dark,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.shield_outlined,
                        color: AppColors.lime,
                        size: 24,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // University Filters Wrap
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _uniFilters.map((uni) {
                    final isSelected = _selectedUniFilter == uni;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedUniFilter = uni),
                      child: Container(
                        margin: const EdgeInsets.only(left: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.lime : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.lime
                                : AppColors.cardBorder,
                            width: 1.2,
                          ),
                        ),
                        child: Text(
                          uni,
                          style: GoogleFonts.cairo(
                            fontSize: 12,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.w600,
                            color: AppColors.dark,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 18),

              // Section Header: Available Units
              Text(
                'الوحدات المتاحة (${displayProperties.length})',
                style: GoogleFonts.cairo(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.dark,
                ),
              ),
              const SizedBox(height: 10),

              // Properties List
              if (displayProperties.isEmpty)
                const EmptyStateWidget(
                  title: 'لا توجد وحدات سكنية معروضة حالياً',
                  subtitle: 'يتم إضافة وتحديث الوحدات السكنية الموثقة باستمرار',
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: displayProperties.length,
                  itemBuilder: (context, index) {
                    final prop = displayProperties[index];
                    return PropertyCard(
                      property: prop,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                PropertyDetailsScreen(property: prop),
                          ),
                        );
                      },
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
