import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/services/admin_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/role_guard.dart';

class AdminAddAdminScreen extends StatefulWidget {
  const AdminAddAdminScreen({super.key});

  @override
  State<AdminAddAdminScreen> createState() => _AdminAddAdminScreenState();
}

class _AdminAddAdminScreenState extends State<AdminAddAdminScreen> {
  final AdminService _adminService = AdminService();
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  String _selectedRole = 'مدير عام للنظام (Super Admin)';
  final List<String> _roles = [
    'مدير عام للنظام (Super Admin)',
    'مشرف إدارة مستخدمين وطلاب',
    'مسؤول حسابات ومالية',
    'مشرف فحص وتوثيق عقارات',
  ];

  List<AdminAccount> _admins = [];
  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
    if (RoleRouter.canAccess(user, RoleAccess.adminOnly)) {
      _load();
    } else {
      _isLoading = false;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final list = await _adminService.fetchAdmins();
    if (mounted) {
      setState(() {
        _admins = list;
        _isLoading = false;
      });
    }
  }

  Future<void> _submitAddAdmin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    final success = await _adminService.addAdmin(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      role: _selectedRole,
    );
    setState(() => _isSubmitting = false);

    if (mounted) {
      if (success) {
        _nameController.clear();
        _emailController.clear();
        _phoneController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تمت إضافة حساب الأدمن بنجاح إلى قاعدة البيانات', style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
            backgroundColor: const Color(0xFF166534),
          ),
        );
        _load();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('حدث خطأ أثناء إضافة الأدمن', style: GoogleFonts.cairo()),
            backgroundColor: const Color(0xFFE11D48),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return RoleGuard(
      access: RoleAccess.adminOnly,
      child: Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward_ios, color: AppColors.dark, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'إضافة وإدارة المشرفين والمديرين',
          style: GoogleFonts.cairo(
            fontWeight: FontWeight.bold,
            fontSize: 17,
            color: AppColors.dark,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Add New Admin Card Form (Match 27-admin-add-admin.png)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardSoft,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'إضافة أدمن / مشرف جديد للنظام',
                      style: GoogleFonts.cairo(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.dark,
                      ),
                    ),
                    const SizedBox(height: 12),

                    CustomTextField(
                      controller: _nameController,
                      labelText: 'الاسم الكامل',
                      hintText: 'مثال: أحمد عبد الله',
                      validator: (val) => val == null || val.trim().isEmpty ? 'يرجى إدخال اسم الأدمن' : null,
                    ),
                    const SizedBox(height: 10),

                    CustomTextField(
                      controller: _emailController,
                      labelText: 'البريد الإلكتروني',
                      hintText: 'admin@domain.com',
                      keyboardType: TextInputType.emailAddress,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) return 'يرجى إدخال البريد الإلكتروني';
                        if (!val.contains('@')) return 'صيغة غير صحيحة';
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),

                    CustomTextField(
                      controller: _phoneController,
                      labelText: 'رقم الهاتف',
                      hintText: '010xxxxxxxx',
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 12),

                    DropdownButtonFormField<String>(
                      initialValue: _selectedRole,
                      decoration: InputDecoration(
                        labelText: 'الدور والصلاحية',
                        labelStyle: GoogleFonts.cairo(color: AppColors.textMuted, fontSize: 13),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: AppColors.cardBorder),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: AppColors.cardBorder),
                        ),
                      ),
                      items: _roles.map((r) => DropdownMenuItem(
                        value: r,
                        child: Text(r, style: GoogleFonts.cairo(fontSize: 13, color: AppColors.dark)),
                      )).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedRole = val);
                      },
                    ),
                    const SizedBox(height: 16),

                    CustomButton(
                      text: 'إضافة الأدمن وتفعيل الصلاحية',
                      isLoading: _isSubmitting,
                      onPressed: _submitAddAdmin,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            Text(
              'المسؤولون والمشرفون الحاليون (${_admins.length})',
              style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.dark),
            ),
            const SizedBox(height: 10),

            if (_isLoading)
              const Center(child: CircularProgressIndicator(color: AppColors.dark))
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _admins.length,
                itemBuilder: (context, index) {
                  final a = _admins[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.cardSoft,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: Colors.white,
                          child: const Icon(Icons.shield, color: AppColors.dark, size: 20),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(a.name, style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.dark)),
                              Text(a.email, style: GoogleFonts.cairo(fontSize: 11, color: AppColors.textMuted)),
                            ],
                          ),
                        ),
                        if (a.isSuperAdmin)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.lime,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'Super Admin',
                              style: GoogleFonts.cairo(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.dark),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            const SizedBox(height: 20),
          ],
        ),
      ),
      ),
    );
  }
}
