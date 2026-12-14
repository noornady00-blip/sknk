import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/models/property_model.dart';
import '../../../core/services/commission_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/property_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/sknk_smart_image.dart';
import 'request_viewing_dialog.dart';

class PropertyDetailsScreen extends StatefulWidget {
  final PropertyModel property;

  const PropertyDetailsScreen({super.key, required this.property});

  @override
  State<PropertyDetailsScreen> createState() => _PropertyDetailsScreenState();
}

class _PropertyDetailsScreenState extends State<PropertyDetailsScreen> {
  int _currentImageIndex = 0;
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _openBookingScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BookingHousingScreen(property: widget.property),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final property = widget.property;
    final auth = Provider.of<AuthProvider?>(context);
    final user = auth?.currentUser;
    final isOwnerRole = user != null && user.isOwner && !user.isAdmin;
    final canViewProperty = property.status == 'active' ||
        (user != null && (user.isAdmin || user.uid == property.ownerId));

    if (!canViewProperty) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_forward_ios, color: AppColors.dark, size: 18),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            'تفاصيل الوحدة',
            style: GoogleFonts.cairo(
              fontWeight: FontWeight.bold,
              color: AppColors.dark,
              fontSize: 16,
            ),
          ),
          centerTitle: true,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.visibility_off_outlined,
                  size: 48,
                  color: AppColors.textMuted,
                ),
                const SizedBox(height: 12),
                Text(
                  'هذه الوحدة غير متاحة للعرض حالياً',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.cairo(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.dark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'قد تكون الوحدة قيد المراجعة أو تم تأجيرها بالفعل.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.cairo(
                    fontSize: 12.5,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final propertyProvider = Provider.of<PropertyProvider>(context);
    final commissionService = Provider.of<CommissionService?>(context);
    final isFav = propertyProvider.isFavorite(property.id);

    final studentPct = commissionService?.effectiveStudentPercent(property) ??
        (property.studentCommissionPercent ??
            CommissionService.defaultStudentPercent);
    final isStudentFree =
        commissionService?.isPropertyFreeForStudent(property) ??
            property.isStudentFeeFree;
    final isOwnerFree =
        commissionService?.isPropertyFreeForOwner(property) ??
            property.isOwnerFeeFree;
    final showFreeBadge =
        isStudentFree || isOwnerFree || property.ownerPaymentStatus == 'free';
    final depositAmount = isStudentFree
        ? 0.0
        : CommissionService.computeAmount(property.priceMonthly, studentPct);

    final displayImages = property.images.isNotEmpty
        ? property.images
        : ['assets/images/file_000000007c748210865321fa1ba2afc8.png'];

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // Image Carousel Header (Match 13-property-details.png)
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                backgroundColor: AppColors.dark,
                elevation: 0,
                leading: Container(
                  margin: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(
                      Icons.arrow_forward_ios,
                      color: AppColors.dark,
                      size: 16,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                actions: [
                  if (!isOwnerRole)
                    Container(
                      margin: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          color: isFav ? const Color(0xFFE11D48) : AppColors.dark,
                          size: 18,
                        ),
                        onPressed: () => propertyProvider.toggleFavorite(property.id),
                      ),
                    ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      PageView.builder(
                        controller: _pageController,
                        itemCount: displayImages.length,
                        onPageChanged: (i) => setState(() => _currentImageIndex = i),
                        itemBuilder: (context, index) {
                          return SknkSmartImage(
                            imagePath: displayImages[index],
                            fit: BoxFit.cover,
                          );
                        },
                      ),
                      // Image Counter Badge
                      Positioned(
                        bottom: 14,
                        left: 14,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.dark.withValues(alpha: 0.75),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${_currentImageIndex + 1}/${displayImages.length}',
                            style: GoogleFonts.cairo(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      if (property.isOwnerVerified)
                        Positioned(
                          bottom: 14,
                          right: 14,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.lime,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.verified, size: 13, color: AppColors.dark),
                                const SizedBox(width: 4),
                                Text(
                                  'مالك موثق',
                                  style: GoogleFonts.cairo(
                                    color: AppColors.dark,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // Property Content Details
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        property.title,
                        style: GoogleFonts.cairo(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.dark,
                        ),
                      ),
                      const SizedBox(height: 6),

                      // Location
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, color: AppColors.textMuted, size: 16),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${property.city} - ${property.district} • بالقرب من ${property.nearestUniversity}',
                              style: GoogleFonts.cairo(
                                fontSize: 12.5,
                                color: AppColors.textMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Walking distance green pill
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0FDF4),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFDCFCE7)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.directions_walk, size: 16, color: Color(0xFF166534)),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '350 متر - 4 دقائق مشياً حتى بوابة ${property.nearestUniversity}',
                                style: GoogleFonts.cairo(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF166534),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Quick Specs Pills
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                        decoration: BoxDecoration(
                          color: AppColors.cardSoft,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildSpecColumn(Icons.home_outlined, property.housingType, 'النوع'),
                            _buildVerticalDivider(),
                            _buildSpecColumn(Icons.bed_outlined, '${property.bedrooms} غرف', 'الغرف'),
                            _buildVerticalDivider(),
                            _buildSpecColumn(Icons.bathtub_outlined, '${property.bathrooms} حمام', 'الحمام'),
                            _buildVerticalDivider(),
                            _buildSpecColumn(Icons.people_outline, '${property.totalSpots} طلاب', 'السعة'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Pricing & Deposit Box (Match 13-property-details.png)
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.cardSoft,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'الإيجار الشهري:',
                                  style: GoogleFonts.cairo(fontSize: 13, color: AppColors.textMuted),
                                ),
                                Text(
                                  '${property.priceMonthly.toInt()} ج.م / شهر',
                                  style: GoogleFonts.cairo(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.dark,
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 16, color: AppColors.cardBorder),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'نسبة المنصة / العربون:',
                                  style: GoogleFonts.cairo(
                                    fontSize: 13,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                                if (isStudentFree)
                                  Row(
                                    children: [
                                      Text(
                                        '${studentPct.toInt()}%',
                                        style: GoogleFonts.cairo(
                                          fontSize: 12,
                                          color: AppColors.textMuted,
                                          decoration:
                                              TextDecoration.lineThrough,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.lime,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          'رفع مجاناً (0 ج.م)',
                                          style: GoogleFonts.cairo(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w900,
                                            color: AppColors.dark,
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                else
                                  Text(
                                    '${depositAmount.toInt()} ج.م (${studentPct.toInt()}%)',
                                    style: GoogleFonts.cairo(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF166534),
                                    ),
                                  ),
                              ],
                            ),
                            if (showFreeBadge && !isStudentFree) ...[
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.centerRight,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFDCFCE7),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'رفع مجاناً على المنصة',
                                    style: GoogleFonts.cairo(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF166534),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Amenities / Features Wrap
                      Text(
                        'المميزات والخدمات المتاحة',
                        style: GoogleFonts.cairo(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.dark,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: (property.amenities.isNotEmpty
                                ? property.amenities
                                : ['واي فاي', 'تكييف', 'مطبخ مجهز', 'غسالة', 'بلكونة'])
                            .map((amenity) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.check_circle_outline, size: 14, color: AppColors.dark),
                                const SizedBox(width: 6),
                                Text(
                                  amenity,
                                  style: GoogleFonts.cairo(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.dark,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),

                      // Description
                      if (property.description.isNotEmpty) ...[
                        Text(
                          'وصف تفصيلي للوحدة السكنية',
                          style: GoogleFonts.cairo(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.dark,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.cardSoft,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            property.description,
                            style: GoogleFonts.cairo(
                              fontSize: 12.5,
                              color: AppColors.dark,
                              height: 1.6,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // Owner Card
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.cardSoft,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: Colors.white,
                              child: const Icon(Icons.person, color: AppColors.dark, size: 26),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    property.ownerName.isNotEmpty ? property.ownerName : 'مالك السكن',
                                    style: GoogleFonts.cairo(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: AppColors.dark,
                                    ),
                                  ),
                                  Text(
                                    'مالك موثق • التنسيق عبر سكنك',
                                    style: GoogleFonts.cairo(
                                      fontSize: 11,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.lime,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.verified_user_rounded,
                                    size: 14,
                                    color: AppColors.dark,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'بوساطة سكنك',
                                    style: GoogleFonts.cairo(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.dark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Escrow Notice Card (Lilac)
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.lavenderNotice,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFD8CCF1)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.shield_outlined, color: Color(0xFF7C3AED), size: 22),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'حماية سكنك: لا تدفع أي مبالغ للمالك مباشرة قبل إتمام المعاينة. يتم حجز المعاينة عبر المنصة لحماية العربون وضمان استرداده.',
                                style: GoogleFonts.cairo(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF4C1D95),
                                  height: 1.45,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 100), // Spacing for sticky bottom bar
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Sticky Bottom Bar (Match 13-property-details.png)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.cardBorder, width: 1.0)),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x0C000000),
                    blurRadius: 10,
                    offset: Offset(0, -3),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${property.priceMonthly.toInt()} ج.م',
                          style: GoogleFonts.cairo(
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            color: AppColors.dark,
                          ),
                        ),
                        Text(
                          'شهرياً غير شامل التأمين',
                          style: GoogleFonts.cairo(
                            fontSize: 10.5,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: isOwnerRole
                          ? Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.cardSoft,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: AppColors.cardBorder),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.visibility_outlined,
                                    size: 16,
                                    color: AppColors.dark,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      'معاينة للمالك — الحجز للطلاب فقط',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.cairo(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.dark,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : CustomButton(
                              text: 'طلب معاينة السكن',
                              isLime: true,
                              icon: Icons.calendar_today_outlined,
                              onPressed: _openBookingScreen,
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecColumn(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, size: 20, color: AppColors.dark),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.cairo(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: AppColors.dark,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.cairo(
            fontSize: 10,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildVerticalDivider() {
    return Container(
      height: 30,
      width: 1,
      color: AppColors.cardBorder,
    );
  }
}
