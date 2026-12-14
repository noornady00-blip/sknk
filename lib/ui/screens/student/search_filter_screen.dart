import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/property_provider.dart';
import '../../widgets/custom_button.dart';

class SearchFilterScreen extends StatefulWidget {
  const SearchFilterScreen({super.key});

  @override
  State<SearchFilterScreen> createState() => _SearchFilterScreenState();
}

class _SearchFilterScreenState extends State<SearchFilterScreen> {
  final _searchController = TextEditingController();

  String _selectedUniversity = 'الكل';
  String _selectedCity = 'الكل';
  String _selectedHousingType = 'الكل';
  double _price = 5000;
  final List<String> _selectedAmenities = [];

  final List<String> _universities = [
    'الكل',
    'جامعة المنيا',
    'جامعة دراية',
    'المنيا الأهلية',
    'جامعة اللوتس',
  ];

  final List<String> _cities = [
    'الكل',
    'المنيا',
    'المنيا الجديدة',
    'ملوي',
  ];

  final List<String> _housingTypes = [
    'الكل',
    'شقة كاملة',
    'غرفة مفردة',
    'سرير بسكن مشترك',
    'استوديو',
  ];

  final List<String> _amenitiesList = [
    'واي فاي',
    'تكييف',
    'مطبخ مجهز',
    'غسالة',
    'مصعد',
    'أمن وحراسة',
    'بلكونة',
  ];

  @override
  void initState() {
    super.initState();
    final p = Provider.of<PropertyProvider>(context, listen: false);
    if (p.selectedUniversity != null && p.selectedUniversity!.isNotEmpty) {
      _selectedUniversity = p.selectedUniversity!;
    }
    if (p.selectedCity != null && p.selectedCity!.isNotEmpty) {
      _selectedCity = p.selectedCity!;
    }
    if (p.selectedHousingType != null && p.selectedHousingType!.isNotEmpty) {
      _selectedHousingType = p.selectedHousingType!;
    }
    _price = p.maxPrice.clamp(500, 10000);
    _selectedAmenities.addAll(p.selectedAmenities);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    final p = Provider.of<PropertyProvider>(context, listen: false);
    p.setSearchQuery(_searchController.text);
    p.setFilter(
      university: _selectedUniversity == 'الكل' ? null : _selectedUniversity,
      city: _selectedCity == 'الكل' ? null : _selectedCity,
      housingType: _selectedHousingType == 'الكل' ? null : _selectedHousingType,
      minPrice: 0,
      maxPrice: _price,
      amenities: _selectedAmenities,
    );
    Navigator.of(context).pop();
  }

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _selectedUniversity = 'الكل';
      _selectedCity = 'الكل';
      _selectedHousingType = 'الكل';
      _price = 5000;
      _selectedAmenities.clear();
    });
    final p = Provider.of<PropertyProvider>(context, listen: false);
    p.setSearchQuery('');
    p.setFilter(
      university: null,
      city: null,
      housingType: null,
      minPrice: 0,
      maxPrice: 10000,
      amenities: [],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward_ios, color: AppColors.dark, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'الفلاتر والبحث الشامل',
          style: GoogleFonts.cairo(
            fontWeight: FontWeight.bold,
            color: AppColors.dark,
            fontSize: 17,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _resetFilters,
            child: Text(
              'إعادة ضبط',
              style: GoogleFonts.cairo(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: const Color(0xFFE11D48),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Search bar
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: AppColors.cardSoft,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: TextField(
                        controller: _searchController,
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.rtl,
                        style: GoogleFonts.cairo(fontSize: 14, color: AppColors.dark),
                        decoration: InputDecoration(
                          hintText: 'ابحث باسم الجامعة، الكلية، أو الحي...',
                          hintTextDirection: TextDirection.rtl,
                          hintStyle: GoogleFonts.cairo(color: AppColors.textPlaceholder, fontSize: 13),
                          border: InputBorder.none,
                          prefixIcon: const Icon(Icons.search, color: AppColors.dark, size: 20),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // University Filter
                    _buildSectionHeader('الجامعة'),
                    const SizedBox(height: 8),
                    _buildChipsGroup(
                      items: _universities,
                      selectedItem: _selectedUniversity,
                      onSelected: (val) => setState(() => _selectedUniversity = val),
                    ),
                    const SizedBox(height: 18),

                    // City Filter
                    _buildSectionHeader('المدينة أو المنطقة'),
                    const SizedBox(height: 8),
                    _buildChipsGroup(
                      items: _cities,
                      selectedItem: _selectedCity,
                      onSelected: (val) => setState(() => _selectedCity = val),
                    ),
                    const SizedBox(height: 18),

                    // Housing Type Filter
                    _buildSectionHeader('نوع السكن'),
                    const SizedBox(height: 8),
                    _buildChipsGroup(
                      items: _housingTypes,
                      selectedItem: _selectedHousingType,
                      onSelected: (val) => setState(() => _selectedHousingType = val),
                    ),
                    const SizedBox(height: 20),

                    // Price Slider
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildSectionHeader('الحد الأقصى للإيجار الشهري'),
                        Text(
                          '${_price.toInt()} ج.م',
                          style: GoogleFonts.cairo(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: AppColors.dark,
                          ),
                        ),
                      ],
                    ),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: AppColors.dark,
                        inactiveTrackColor: AppColors.cardSoft,
                        thumbColor: AppColors.dark,
                        overlayColor: AppColors.lime.withValues(alpha: 0.3),
                      ),
                      child: Slider(
                        value: _price,
                        min: 500,
                        max: 10000,
                        divisions: 19,
                        onChanged: (val) => setState(() => _price = val),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Amenities Filter
                    _buildSectionHeader('المميزات والخدمات المطلوبة'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _amenitiesList.map((amenity) {
                        final isSelected = _selectedAmenities.contains(amenity);
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              if (isSelected) {
                                _selectedAmenities.remove(amenity);
                              } else {
                                _selectedAmenities.add(amenity);
                              }
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.lime : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected ? AppColors.lime : AppColors.cardBorder,
                                width: 1.2,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (isSelected) ...[
                                  const Icon(Icons.check, size: 14, color: AppColors.dark),
                                  const SizedBox(width: 4),
                                ],
                                Text(
                                  amenity,
                                  style: GoogleFonts.cairo(
                                    fontSize: 12,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                    color: AppColors.dark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Bottom Submit Button (Match 12-search-filter.png)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.cardBorder)),
              ),
              child: CustomButton(
                text: 'تطبيق الفلترة والبحث',
                onPressed: _applyFilters,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.cairo(
        fontSize: 14,
        fontWeight: FontWeight.w800,
        color: AppColors.dark,
      ),
    );
  }

  Widget _buildChipsGroup({
    required List<String> items,
    required String selectedItem,
    required ValueChanged<String> onSelected,
  }) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items.map((item) {
        final isSelected = selectedItem == item;
        return GestureDetector(
          onTap: () => onSelected(item),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.lime : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected ? AppColors.lime : AppColors.cardBorder,
                width: 1.2,
              ),
            ),
            child: Text(
              item,
              style: GoogleFonts.cairo(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: AppColors.dark,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
