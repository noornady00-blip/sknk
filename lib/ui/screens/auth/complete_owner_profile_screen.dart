import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/egypt_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/profile_photo_picker_sheet.dart';
import '../../widgets/role_guard.dart';
import '../../widgets/sknk_user_avatar.dart';
import '../owner/owner_main_navigation.dart';
import 'choose_role_screen.dart';

class CompleteOwnerProfileScreen extends StatefulWidget {
  const CompleteOwnerProfileScreen({super.key});

  @override
  State<CompleteOwnerProfileScreen> createState() =>
      _CompleteOwnerProfileScreenState();
}

class _CompleteOwnerProfileScreenState
    extends State<CompleteOwnerProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _customCityController = TextEditingController();

  String _selectedGovernorate = 'المنيا';
  String? _selectedCity;
  String _ownerType = 'مالك أصلي للوحدة';
  String? _profileImageUrl;
  bool _isUploadingPhoto = false;

  final List<String> _ownerTypes = [
    'مالك أصلي للوحدة',
    'مفوض قانونياً بإدارة العقار وتأجيره',
    'صاحب سكن طلابي / فندقي',
  ];

  @override
  void initState() {
    super.initState();
    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
    if (user != null) {
      _nameController.text = user.name;
      _phoneController.text = user.phoneNumber;
      _whatsappController.text = user.whatsappNumber;
      _profileImageUrl = user.profileImageUrl;

      if (user.ownerType != null && _ownerTypes.contains(user.ownerType)) {
        _ownerType = user.ownerType!;
      }

      // Restore "المنيا - حي الجامعة" cleanly into governorate + city
      final savedCity = user.city?.trim() ?? '';
      if (savedCity.contains(' - ')) {
        final parts = savedCity.split(' - ');
        if (parts.length >= 2 && EgyptData.governorates.contains(parts.first)) {
          _selectedGovernorate = parts.first;
          final parsedCity = parts.sublist(1).join(' - ');
          if (EgyptData.getCenters(_selectedGovernorate).contains(parsedCity)) {
            _selectedCity = parsedCity;
          } else if (parsedCity.isNotEmpty) {
            _selectedCity = 'مكان آخر';
            _customCityController.text = parsedCity;
          }
        }
      } else if (user.governorate != null &&
          EgyptData.governorates.contains(user.governorate)) {
        _selectedGovernorate = user.governorate!;
        if (EgyptData.getCenters(_selectedGovernorate).contains(savedCity)) {
          _selectedCity = savedCity;
        } else if (savedCity.isNotEmpty) {
          _selectedCity = 'مكان آخر';
          _customCityController.text = savedCity;
        }
      }
    }
    _selectedCity ??= EgyptData.getCenters(_selectedGovernorate).firstOrNull;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _whatsappController.dispose();
    _customCityController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    await showProfilePhotoPickerSheet(
      context,
      saveDirectlyToProfile: false,
      currentImageUrl: _profileImageUrl,
      onLoadingChanged: (val) {
        if (mounted) setState(() => _isUploadingPhoto = val);
      },
      onImagePicked: (url) {
        if (mounted) setState(() => _profileImageUrl = url);
      },
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCity == null || _selectedCity!.isEmpty) {
      _showToast('يرجى اختيار المدينة أو الحي');
      return;
    }
    final effectiveCity = _selectedCity == 'مكان آخر'
        ? _customCityController.text.trim()
        : _selectedCity!;
    if (effectiveCity.isEmpty) {
      _showToast('يرجى كتابة اسم المكان');
      return;
    }

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final success = await auth.completeOwnerProfile(
      name: _nameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      whatsappNumber: _whatsappController.text.trim().isNotEmpty
          ? _whatsappController.text.trim()
          : _phoneController.text.trim(),
      city: '$_selectedGovernorate - $effectiveCity',
      ownerType: _ownerType,
      profileImageUrl: _profileImageUrl,
    );

    if (!mounted) return;

    if (success) {
      if (_profileImageUrl == null) {
        await auth.updateProfileImage(null);
      }
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const OwnerMainNavigation()),
        (route) => false,
      );
    } else {
      _showToast(auth.errorMessage ?? 'حدث خطأ أثناء حفظ البيانات');
    }
  }

  void _showToast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,
          style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final cities = EgyptData.getCenters(_selectedGovernorate);
    final avatarDisplayName = _nameController.text.trim().isNotEmpty
        ? _nameController.text.trim()
        : 'المالك';

    return RoleGuard(
      access: RoleAccess.ownerProfileSetup,
      child: Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_forward_ios,
            color: AppColors.dark,
            size: 18,
          ),
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const ChooseRoleScreen()),
              );
            }
          },
        ),
        title: Text(
          'استكمال بيانات المالك',
          style: GoogleFonts.cairo(
            fontWeight: FontWeight.bold,
            color: AppColors.dark,
            fontSize: 17,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Welcome Hero Notice
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.lavenderNotice,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFD8CCF1)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: const BoxDecoration(
                          color: AppColors.dark,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.real_estate_agent_rounded,
                          color: AppColors.lime,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'مرحباً بك شريكنا العزيز',
                              style: GoogleFonts.cairo(
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                color: AppColors.dark,
                              ),
                            ),
                            Text(
                              'أكمل بياناتك لبدء إضافة وحداتك السكنية واستقبال حجوزات الطلاب عبر سكنك.',
                              style: GoogleFonts.cairo(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF4C1D95),
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Real Profile Image Picker Card
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 18,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.cardSoft,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Column(
                    children: [
                      SknkUserAvatar(
                        imageUrl: _profileImageUrl,
                        userName: avatarDisplayName,
                        radius: 48,
                        isUploading: _isUploadingPhoto,
                        onEditTap: _pickPhoto,
                      ),
                      const SizedBox(height: 10),
                      TextButton.icon(
                        onPressed: _isUploadingPhoto ? null : _pickPhoto,
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.dark,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: const BorderSide(color: AppColors.cardBorder),
                          ),
                        ),
                        icon: const Icon(
                          Icons.add_a_photo_outlined,
                          size: 16,
                          color: AppColors.dark,
                        ),
                        label: Text(
                          _profileImageUrl != null &&
                                  _profileImageUrl!.isNotEmpty
                              ? 'تغيير الصورة الشخصية'
                              : 'إضافة صورة شخصية من المعرض أو الكاميرا',
                          style: GoogleFonts.cairo(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.dark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Full Name
                CustomTextField(
                  controller: _nameController,
                  labelText: 'الاسم بالكامل',
                  hintText: 'مثال: م. أحمد محمد إبراهيم',
                  prefixIcon: Icons.person_outline_rounded,
                  onChanged: (_) => setState(() {}),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'يرجى كتابة الاسم بالكامل';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // Primary Phone
                CustomTextField(
                  controller: _phoneController,
                  labelText: 'رقم الهاتف الأساسي',
                  hintText: 'مثال: 01012345678',
                  keyboardType: TextInputType.phone,
                  prefixIcon: Icons.phone_android_outlined,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'يرجى كتابة رقم الهاتف';
                    }
                    if (val.trim().length < 10) {
                      return 'رقم الهاتف غير صحيح';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // WhatsApp (Mediation-consistent label)
                CustomTextField(
                  controller: _whatsappController,
                  labelText: 'رقم الواتساب للتنسيق مع إدارة سكنك',
                  hintText: 'مثال: 01012345678',
                  keyboardType: TextInputType.phone,
                  prefixIcon: Icons.chat_bubble_outline_rounded,
                ),
                const SizedBox(height: 18),

                // Governorate Chips (1-tap quick choice)
                Text(
                  'المحافظة',
                  style: GoogleFonts.cairo(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.dark,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: EgyptData.governorates.map((gov) {
                    final isSel = _selectedGovernorate == gov;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedGovernorate = gov;
                            _selectedCity =
                                EgyptData.getCenters(gov).firstOrNull;
                          });
                        },
                        child: Container(
                          margin: EdgeInsets.only(
                            left: gov == EgyptData.governorates.first ? 8 : 0,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: isSel ? AppColors.lime : AppColors.cardSoft,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color:
                                  isSel ? AppColors.dark : AppColors.cardBorder,
                              width: isSel ? 1.4 : 1.0,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (isSel) ...[
                                const Icon(
                                  Icons.check_circle_rounded,
                                  size: 16,
                                  color: AppColors.dark,
                                ),
                                const SizedBox(width: 6),
                              ],
                              Text(
                                gov,
                                style: GoogleFonts.cairo(
                                  fontSize: 13,
                                  fontWeight: isSel
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: AppColors.dark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // City / District Dropdown matching CustomTextField
                Text(
                  'المدينة / الحي / المركز',
                  style: GoogleFonts.cairo(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.dark,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.cardSoft,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      dropdownColor: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      value:
                          cities.contains(_selectedCity) ? _selectedCity : null,
                      hint: Text(
                        'اختر المدينة أو المركز',
                        textDirection: TextDirection.rtl,
                        style: GoogleFonts.cairo(
                          color: AppColors.textPlaceholder,
                          fontSize: 13,
                        ),
                      ),
                      icon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: AppColors.dark,
                      ),
                      items: cities.map((item) {
                        return DropdownMenuItem<String>(
                          value: item,
                          child: Row(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                size: 17,
                                color: AppColors.textMuted,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  item,
                                  textDirection: TextDirection.rtl,
                                  style: GoogleFonts.cairo(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.dark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _selectedCity = val),
                    ),
                  ),
                ),
                if (_selectedCity == 'مكان آخر') ...[
                  const SizedBox(height: 12),
                  CustomTextField(
                    controller: _customCityController,
                    labelText: 'اكتب اسم المكان *',
                    hintText: 'مثال: عزبة شاهين، أرض المولد...',
                    prefixIcon: Icons.edit_location_alt_outlined,
                    validator: (val) {
                      if (_selectedCity == 'مكان آخر' &&
                          (val == null || val.trim().isEmpty)) {
                        return 'يرجى كتابة اسم المكان';
                      }
                      return null;
                    },
                  ),
                ],
                const SizedBox(height: 18),

                // Legal Owner Role Interactive Cards
                Text(
                  'صفة المستخدم بالنسبة للوحدة',
                  style: GoogleFonts.cairo(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.dark,
                  ),
                ),
                const SizedBox(height: 8),
                Column(
                  children: _ownerTypes.map((type) {
                    final isSel = _ownerType == type;
                    return GestureDetector(
                      onTap: () => setState(() => _ownerType = type),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: isSel ? AppColors.lime : AppColors.cardSoft,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color:
                                isSel ? AppColors.dark : AppColors.cardBorder,
                            width: isSel ? 1.4 : 1.0,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isSel
                                  ? Icons.radio_button_checked_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              size: 18,
                              color: isSel
                                  ? AppColors.dark
                                  : AppColors.textPlaceholder,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                type,
                                style: GoogleFonts.cairo(
                                  fontSize: 13,
                                  fontWeight: isSel
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: AppColors.dark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 22),

                // Submit Button
                CustomButton(
                  text: 'حفظ البيانات والمتابعة للوحة المالك',
                  isLime: true,
                  icon: Icons.check_circle_outline_rounded,
                  isLoading: auth.isLoading,
                  onPressed: _submit,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }
}
