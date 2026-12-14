import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/page_transitions.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/property_provider.dart';
import '../../../providers/viewing_provider.dart';
import '../../widgets/role_guard.dart';
import '../student/student_main_navigation.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isSignUpMode = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _routeAfterAuth() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final propProvider = Provider.of<PropertyProvider?>(context, listen: false);
    final viewingProvider =
        Provider.of<ViewingProvider?>(context, listen: false);
    final user = authProvider.currentUser;

    viewingProvider?.clear();
    if (propProvider != null) {
      propProvider.refreshForUser(user);
    }

    final target = RoleRouter.homeForUser(user);

    Navigator.of(context).pushAndRemoveUntil(
      SknkPageRoute(page: target),
      (route) => false,
    );
  }

  Future<void> _submitEmailAuth() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = Provider.of<AuthProvider>(context, listen: false);
    bool success;

    if (_isSignUpMode) {
      success = await auth.signUpWithEmail(
        _emailController.text,
        _passwordController.text,
        _nameController.text.trim().isEmpty ? 'مستخدم سكنك' : _nameController.text.trim(),
      );
    } else {
      success = await auth.signInWithEmail(
        _emailController.text,
        _passwordController.text,
      );
    }

    if (!mounted) return;

    if (success) {
      _routeAfterAuth();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            auth.errorMessage ?? 'حدث خطأ في المصادقة',
            style: GoogleFonts.cairo(),
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _submitGoogleAuth() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final success = await auth.signInWithGoogle();

    if (!mounted) return;

    if (success) {
      _routeAfterAuth();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            auth.errorMessage ?? 'تعذر تسجيل الدخول عبر Google',
            style: GoogleFonts.cairo(),
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Brand Logo (matching 03-login.png)
                    Center(
                      child: Container(
                        width: 82,
                        height: 82,
                        decoration: BoxDecoration(
                          color: AppColors.dark,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.dark.withValues(alpha: 0.12),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.asset(
                          'assets/images/logo.jpg',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Icon(
                            Icons.all_inclusive_rounded,
                            size: 42,
                            color: AppColors.lime,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Heading
                    Text(
                      _isSignUpMode ? 'إنشاء حساب جديد' : 'أهلاً بك في سكنك',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.cairo(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: AppColors.dark,
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Subtitle
                    Text(
                      _isSignUpMode
                          ? 'أدخل بياناتك للانضمام إلى منصة سكنك'
                          : 'سجّل دخولك لمتابعة البحث عن سكنك',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.cairo(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Name Field (if in Sign Up mode)
                    if (_isSignUpMode) ...[
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'الاسم بالكامل',
                          style: GoogleFonts.cairo(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.dark,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _nameController,
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.rtl,
                        decoration: const InputDecoration(
                          hintText: 'مثال: أحمد محمود السيد',
                        ),
                        validator: (value) {
                          if (_isSignUpMode && (value == null || value.trim().isEmpty)) {
                            return 'يرجى إدخال الاسم';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Email Field
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        'البريد الإلكتروني',
                        style: GoogleFonts.cairo(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.dark,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.ltr,
                      decoration: const InputDecoration(
                        hintText: 'name@example.com',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'يرجى إدخال البريد الإلكتروني';
                        }
                        if (!value.contains('@')) {
                          return 'بريد إلكتروني غير صالح';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Password Field
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        'كلمة المرور',
                        style: GoogleFonts.cairo(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.dark,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: !_isPasswordVisible,
                      textAlign: TextAlign.right,
                      decoration: InputDecoration(
                        hintText: '••••••••',
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isPasswordVisible ? Icons.visibility_off : Icons.visibility,
                            color: AppColors.textLight,
                            size: 20,
                          ),
                          onPressed: () {
                            setState(() => _isPasswordVisible = !_isPasswordVisible);
                          },
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.length < 6) {
                          return 'كلمة المرور يجب أن لا تقل عن 6 أحرف';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),

                    // Submit Button: Dark (matching 03-login.png)
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: auth.isLoading ? null : _submitEmailAuth,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.dark,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        child: auth.isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                _isSignUpMode ? 'إنشاء الحساب' : 'تسجيل الدخول',
                                style: GoogleFonts.cairo(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Divider with "أو"
                    Row(
                      children: [
                        const Expanded(child: Divider(color: Color(0xFFEEEAF6))),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14.0),
                          child: Text(
                            'أو',
                            style: GoogleFonts.cairo(
                              fontSize: 12,
                              color: AppColors.textLight,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const Expanded(child: Divider(color: Color(0xFFEEEAF6))),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Google Sign-In Button: White outlined (matching 03-login.png)
                    SizedBox(
                      height: 52,
                      child: OutlinedButton(
                        onPressed: auth.isLoading ? null : _submitGoogleAuth,
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.dark,
                          side: const BorderSide(color: Color(0xFFEAE6F2)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'تسجيل الدخول عبر Google',
                              style: GoogleFonts.cairo(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.dark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Browse as Guest Button
                    SizedBox(
                      height: 50,
                      child: TextButton.icon(
                        onPressed: auth.isLoading
                            ? null
                            : () {
                                Navigator.of(context).pushReplacement(
                                  SknkPageRoute(
                                    page: const StudentMainNavigation(),
                                  ),
                                );
                              },
                        style: TextButton.styleFrom(
                          backgroundColor: AppColors.cardSoft,
                          foregroundColor: AppColors.dark,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                            side: const BorderSide(color: AppColors.cardBorder),
                          ),
                        ),
                        icon: const Icon(
                          Icons.explore_outlined,
                          size: 19,
                          color: AppColors.dark,
                        ),
                        label: Text(
                          'تصفح التطبيق كزائر',
                          style: GoogleFonts.cairo(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.dark,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Toggle Login / Sign Up Link
                    Center(
                      child: GestureDetector(
                        onTap: () {
                          setState(() => _isSignUpMode = !_isSignUpMode);
                        },
                        child: Text.rich(
                          TextSpan(
                            text: _isSignUpMode
                                ? 'لديك حساب بالفعل؟ '
                                : 'ليس لديك حساب؟ ',
                            style: GoogleFonts.cairo(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                            children: [
                              TextSpan(
                                text: _isSignUpMode
                                    ? 'تسجيل الدخول'
                                    : 'إنشاء حساب جديد',
                                style: GoogleFonts.cairo(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.dark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
