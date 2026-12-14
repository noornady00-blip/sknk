import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../providers/property_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/property_card.dart';
import 'property_details_screen.dart';

class FavoritesScreen extends StatelessWidget {
  final VoidCallback? onExplore;

  const FavoritesScreen({super.key, this.onExplore});

  @override
  Widget build(BuildContext context) {
    final propertyProvider = Provider.of<PropertyProvider>(context);
    final favorites = propertyProvider.favoriteProperties;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.favorite, color: Color(0xFFE11D48), size: 20),
            const SizedBox(width: 8),
            Text(
              'الوحدات المحفوظة',
              style: GoogleFonts.cairo(
                fontWeight: FontWeight.bold,
                color: AppColors.dark,
                fontSize: 17,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: favorites.isEmpty
            ? EmptyStateWidget(
                title: 'لا توجد وحدات في المفضلة',
                subtitle: 'احفظ الوحدات التي تنال إعجابك لتتمكن من الرجوع إليها ومقارنتها في أي وقت',
                buttonText: 'استكشف الوحدات الآن',
                onButtonPressed: onExplore,
              )
            : Column(
                children: [
                  // Top refresh / sync bar (Match 09-student-tab-favorites.png)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.dark,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: () => propertyProvider.init(),
                        icon: const Icon(Icons.refresh, size: 18),
                        label: Text(
                          'تحديث كل الوحدات المحفوظة',
                          style: GoogleFonts.cairo(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Favorites List
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      itemCount: favorites.length,
                      itemBuilder: (context, index) {
                        final prop = favorites[index];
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
                  ),
                ],
              ),
      ),
    );
  }
}
