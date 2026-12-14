import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/services/image_compression_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/role_guard.dart';
import '../../widgets/sknk_smart_image.dart';
import '../student/student_main_navigation.dart';
import 'choose_role_screen.dart';

class CompleteStudentProfileScreen extends StatefulWidget {
  const CompleteStudentProfileScreen({super.key});

  @override
  State<CompleteStudentProfileScreen> createState() =>
      _CompleteStudentProfileScreenState();
}

class _CompleteStudentProfileScreenState
    extends State<CompleteStudentProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _facultyController = TextEditingController();
  final _districtController = TextEditingController();

  String _selectedGovernorate = 'المنيا';
  String _selectedCenter = 'المنيا';
  String _selectedUniversity = 'جامعة المنيا';
  String _selectedStudyYear = 'الثانية';
  String? _studentIdCardUrl;
  bool _isProcessingCard = false;
  final ImagePicker _picker = ImagePicker();

  final List<String> _universitiesList = [
    'جامعة المنيا',
    'جامعة دراية',
    'المنيا الأهلية',
    'جامعة اللوتس',
    'جامعة أخرى',
  ];

  final List<String> _studyYears = [
    'الأولى',
    'الثانية',
    'الثالثة',
    'الرابعة',
    'دراسات عليا',
  ];

  final List<String> _citiesList = [
    'المنيا',
    'المنيا الجديدة',
    'ملوي',
    'سمالوط',
  ];

  @override
  void initState() {
    super.initState();
    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
    if (user != null) {
      _nameController.text = user.name;
      _phoneController.text = user.phoneNumber;
      _whatsappController.text = user.whatsappNumber;
      if (user.governorate != null && user.governorate!.isNotEmpty) {
        _selectedGovernorate = user.governorate!;
      }
      if (user.center != null && user.center!.isNotEmpty) {
        _selectedCenter = user.center!;
      }
      if (user.university != null && user.university!.isNotEmpty) {
        _selectedUniversity = user.university!;
      }
      if (user.faculty != null && user.faculty!.isNotEmpty) {
        _facultyController.text = user.faculty!;
      }
      _studentIdCardUrl = user.studentIdCardUrl;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _whatsappController.dispose();
    _facultyController.dispose();
    _districtController.dispose();
    super.dispose();
  }

  Future<void> _pickIdCard(ImageSource source) async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: source,
        imageQuality: 65,
        maxWidth: 960,
      );
      if (photo == null) return;

      setState(() => _isProcessingCard = true);
      final processedUrl = await ImageCompressionService.processImage(
        file: photo,
        propertyId: 'student_cards',
      );
      if (mounted) {
        setState(() {
          _studentIdCardUrl = processedUrl;
          _isProcessingCard = false;
        });
        _showToast('تم إرفاق صورة مستند التحقق بنجاح ✅', isSuccess: true);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessingCard = false);
        _showToast('تعذر رفع الصورة، يرجى المحاولة ثانية');
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_studentIdCardUrl == null || _studentIdCardUrl!.isEmpty) {
      _showToast(
        'يرجى رفع صورة كارنيه الكلية أو بطاقة الرقم القومي لتوثيق الحساب',
      );
      return;
    }

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final facultyText = _facultyController.text.trim().isNotEmpty
        ? _facultyController.text.trim()
        : 'كلية عامة';

    final success = await auth.completeStudentProfile(
      name: _nameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      whatsappNumber: _whatsappController.text.trim().isNotEmpty
          ? _whatsappController.text.trim()
          : _phoneController.text.trim(),
      governorate: _selectedGovernorate,
      center: _selectedCenter,
      university: _selectedUniversity,
      faculty: '$facultyText - الفرقة $_selectedStudyYear',
      studentIdCardUrl: _studentIdCardUrl,
    );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const StudentMainNavigation()),
        (route) => false,
      );
    } else {
      _showToast(auth.errorMessage ?? 'حدث خطأ أثناء حفظ البيانات');
    }
  }

  void _showToast(String msg, {bool isSuccess = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,
          style: GoogleFonts.cairo(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: isSuccess
            ? const Color(0xFF166534)
            : const Color(0xFF9F1239),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return RoleGuard(
      access: RoleAccess.studentProfileSetup,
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
            size: 20,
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
          'تسجيل حساب طالب جديد',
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
                // Lilac Info Notice
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.lavenderNotice,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFD8CCF1),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.lightbulb_outline,
                        color: Color(0xFF7C3AED),
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'بيانات التحقق ضرورية لضمان أمان السكن وسرعة التواصل وحجز المعاينات بدون وسطاء.',
                          style: GoogleFonts.cairo(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF4C1D95),
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Name
                CustomTextField(
                  controller: _nameController,
                  labelText: 'الاسم الرباعي كما في بطاقة الرقم القومي',
                  hintText: 'مثال: نور محمد علي إبراهيم',
                  prefixIcon: Icons.person_outline,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'يرجى كتابة الاسم الرباعي';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // Phone
                CustomTextField(
                  controller: _phoneController,
                  labelText: 'رقم هاتف الطالب',
                  hintText: 'مثال: 01012345678',
                  keyboardType: TextInputType.phone,
                  prefixIcon: Icons.phone_android_outlined,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'يرجى كتابة رقم الهاتف';
                    }
                    if (val.trim().length < 10) return 'رقم الهاتف غير صحيح';
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // WhatsApp
                CustomTextField(
                  controller: _whatsappController,
                  labelText: 'رقم الواتساب للتواصل',
                  hintText: 'مثال: 01012345678 (للتنسيق الفوري للمعاينة)',
                  keyboardType: TextInputType.phone,
                  prefixIcon: Icons.chat_outlined,
                ),
                const SizedBox(height: 18),

                // University Selector
                Text(
                  'الجامعة المقيد بها',
                  style: GoogleFonts.cairo(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.dark,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _universitiesList.map((uni) {
                    final isSelected = _selectedUniversity == uni;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedUniversity = uni),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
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
                const SizedBox(height: 16),

                // Faculty
                CustomTextField(
                  controller: _facultyController,
                  labelText: 'الكلية / التخصص',
                  hintText: 'مثال: طب بشري / هندسة / صيدلة / حاسبات',
                  prefixIcon: Icons.school_outlined,
                ),
                const SizedBox(height: 16),

                // Study Year
                Text(
                  'الفرقة الدراسية',
                  style: GoogleFonts.cairo(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.dark,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _studyYears.map((year) {
                    final isSelected = _selectedStudyYear == year;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedStudyYear = year),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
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
                          year,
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
                const SizedBox(height: 16),

                // City / Center Selector
                Text(
                  'المدينة / المركز التابع له',
                  style: GoogleFonts.cairo(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.dark,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _citiesList.map((city) {
                    final isSelected = _selectedCenter == city;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedCenter = city),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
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
                          city,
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
                const SizedBox(height: 20),

                // Student ID Card Verification Upload Box
                Text(
                  'مستند إثبات الهوية أو كارنيه الكلية (مطلوب)',
                  style: GoogleFonts.cairo(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.dark,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.cardSoft,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _studentIdCardUrl != null
                          ? const Color(0xFF166534)
                          : AppColors.cardBorder,
                      width: 1.2,
                    ),
                  ),
                  child: Column(
                    children: [
                      if (_studentIdCardUrl != null &&
                          _studentIdCardUrl!.isNotEmpty) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            height: 140,
                            width: double.infinity,
                            child: SknkSmartImage(
                              imagePath: _studentIdCardUrl!,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.check_circle,
                              color: Color(0xFF166534),
                              size: 18,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'تم إرفاق المستند بنجاح',
                              style: GoogleFonts.cairo(
                                color: const Color(0xFF166534),
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ] else ...[
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: const BoxDecoration(
                            color: Color(0xFFE8E2F8),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.badge_outlined,
                            size: 32,
                            color: Color(0xFF6D28D9),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'ارفع صورة كارنيه الكلية أو بطاقة الرقم القومي',
                          style: GoogleFonts.cairo(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.dark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'للتحقق من حسابك ومنحك شارة "طالب موثق"',
                          style: GoogleFonts.cairo(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (_isProcessingCard)
                        const Padding(
                          padding: EdgeInsets.all(12),
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.dark,
                          ),
                        )
                      else
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: AppColors.dark,
                                  side: const BorderSide(
                                    color: AppColors.cardBorder,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                ),
                                onPressed: () =>
                                    _pickIdCard(ImageSource.gallery),
                                icon: const Icon(
                                  Icons.photo_library_outlined,
                                  size: 16,
                                ),
                                label: Text(
                                  _studentIdCardUrl != null
                                      ? 'تغيير من المعرض'
                                      : 'من المعرض',
                                  style: GoogleFonts.cairo(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: AppColors.dark,
                                  side: const BorderSide(
                                    color: AppColors.cardBorder,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                ),
                                onPressed: () =>
                                    _pickIdCard(ImageSource.camera),
                                icon: const Icon(
                                  Icons.camera_alt_outlined,
                                  size: 16,
                                ),
                                label: Text(
                                  _studentIdCardUrl != null
                                      ? 'تغيير بالكاميرا'
                                      : 'التقاط صورة',
                                  style: GoogleFonts.cairo(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // Submit Button
                CustomButton(
                  text: 'حفظ وإنشاء الحساب',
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
