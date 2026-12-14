import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/models/user_model.dart';
import '../../../core/services/admin_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../widgets/role_guard.dart';
import '../../widgets/sknk_smart_image.dart';
import 'admin_dashboard_screen.dart';

class AdminStudentsScreen extends StatefulWidget {
  const AdminStudentsScreen({super.key});

  @override
  State<AdminStudentsScreen> createState() => _AdminStudentsScreenState();
}

class _AdminStudentsScreenState extends State<AdminStudentsScreen> {
  final AdminService _adminService = AdminService();
  final TextEditingController _searchController = TextEditingController();

  List<UserModel> _allStudents = [];
  List<UserModel> _filteredStudents = [];
  bool _isLoading = true;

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
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final list = await _adminService.fetchStudents();
    if (mounted) {
      setState(() {
        _allStudents = list;
        _filterList(_searchController.text);
        _isLoading = false;
      });
    }
  }

  void _filterList(String query) {
    if (query.trim().isEmpty) {
      _filteredStudents = List.from(_allStudents);
    } else {
      final q = query.toLowerCase().trim();
      _filteredStudents = _allStudents.where((u) {
        return u.name.toLowerCase().contains(q) ||
            u.email.toLowerCase().contains(q) ||
            u.phoneNumber.contains(q) ||
            (u.university?.toLowerCase().contains(q) ?? false);
      }).toList();
    }
  }

  void _callPhone(String phone) async {
    if (phone.isEmpty) return;
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  void _openWhatsapp(String phone) async {
    if (phone.isEmpty) return;
    final cleanPhone = phone.replaceAll('+', '').replaceAll(' ', '');
    final uri = Uri.parse('https://wa.me/2$cleanPhone?text=مرحبًا بك من إدارة منصة سكنك');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _showStudentIdCard(UserModel student) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.badge_rounded, color: AppColors.bordo, size: 24),
                      const SizedBox(width: 8),
                      Text(
                        'كارنيه الطالب (للأدمن فقط)',
                        style: GoogleFonts.cairo(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.bordo,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F3D3A).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.security_rounded, size: 16, color: Color(0xFF0F3D3A)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'صورة الكارنيه معروضة لإدارة سكنك حصرياً للتحقق من هوية الطالب.',
                        style: GoogleFonts.cairo(
                          fontSize: 11,
                          color: const Color(0xFF0F3D3A),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: student.studentIdCardUrl != null && student.studentIdCardUrl!.isNotEmpty
                    ? SknkSmartImage(
                        imagePath: student.studentIdCardUrl!,
                        height: 220,
                        width: double.infinity,
                        fit: BoxFit.contain,
                      )
                    : Container(
                        height: 160,
                        color: const Color(0xFFF5EBE1),
                        child: Center(
                          child: Text(
                            'لم يتم إرفاق صورة الكارنيه بعد',
                            style: GoogleFonts.cairo(color: AppColors.textSecondary),
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 14),
              Text(
                'الاسم: ${student.name}',
                style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              Text(
                'الجامعة: ${student.university ?? "جامعة المنيا"} • الكلية: ${student.faculty ?? "عام"}',
                style: GoogleFonts.cairo(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.bordo,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text('إغلاق الفحص', style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDeleteUser(UserModel user) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'حذف حساب الطالب',
          style: GoogleFonts.cairo(fontWeight: FontWeight.bold, color: const Color(0xFFE53935)),
        ),
        content: Text(
          'هل أنت متأكد من رغبتك في حذف حساب "${user.name}" نهائياً من قاعدة البيانات؟',
          style: GoogleFonts.cairo(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('إلغاء', style: GoogleFonts.cairo()),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE53935)),
            onPressed: () async {
              Navigator.of(ctx).pop();
              await _adminService.deleteUser(user.uid);
              _load();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('تم حذف حساب الطالب بنجاح', style: GoogleFonts.cairo()),
                  ),
                );
              }
            },
            child: Text('حذف الحساب', style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RoleGuard(
      access: RoleAccess.adminOnly,
      child: Scaffold(
      backgroundColor: const Color(0xFFFAF5ED),
      appBar: AppBar(
        backgroundColor: AppColors.bordo,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          tooltip: 'رجوع',
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
              );
            }
          },
        ),
        title: Text(
          'إدارة مستخدمي الطلبة (${_allStudents.length})',
          style: GoogleFonts.cairo(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Search Input
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _filterList(val)),
              decoration: InputDecoration(
                hintText: 'ابحث بالاسم، الجامعة، الهاتف أو الإيميل...',
                hintStyle: GoogleFonts.cairo(fontSize: 13, color: const Color(0xFF9E9E9E)),
                prefixIcon: const Icon(Icons.search, color: AppColors.bordo),
                filled: true,
                fillColor: const Color(0xFFFAF5ED),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFFEFE9DE)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFFEFE9DE)),
                ),
              ),
            ),
          ),

          // Students List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.bordo))
                : _filteredStudents.isEmpty
                    ? Center(
                        child: Text(
                          'لا يوجد طلاب مطابقين لخيارات البحث',
                          style: GoogleFonts.cairo(fontSize: 14, color: Colors.grey),
                        ),
                      )
                    : RefreshIndicator(
                        color: AppColors.bordo,
                        onRefresh: _load,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _filteredStudents.length,
                          itemBuilder: (context, index) {
                            final student = _filteredStudents[index];
                            return _buildStudentCard(student);
                          },
                        ),
                      ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildStudentCard(UserModel student) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF0EAE1), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: const Color(0xFF0F3D3A).withValues(alpha: 0.12),
                child: Text(
                  student.name.isNotEmpty ? student.name[0] : 'ط',
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: const Color(0xFF0F3D3A),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student.name,
                      style: GoogleFonts.cairo(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1E1E1E),
                      ),
                    ),
                    Text(
                      student.email,
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        color: const Color(0xFF777777),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFE53935), size: 22),
                tooltip: 'حذف الحساب',
                onPressed: () => _confirmDeleteUser(student),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: Color(0xFFF0EAE1)),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.school_outlined, size: 16, color: Color(0xFF0F3D3A)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${student.university ?? "جامعة غير محددة"} - ${student.faculty ?? "كلية غير محددة"}',
                  style: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF444444)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 16, color: Color(0xFF6C151E)),
              const SizedBox(width: 6),
              Text(
                '${student.governorate ?? "المحافظة"} - ${student.center ?? "المنطقة"}',
                style: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF666666)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: () => _showStudentIdCard(student),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: student.studentIdCardUrl != null ? const Color(0xFF0F3D3A) : const Color(0xFFD97706),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.badge_rounded, size: 15, color: Colors.white),
                  const SizedBox(width: 6),
                  Text(
                    student.studentIdCardUrl != null ? 'فحص صورة كارنيه الطالب (للأدمن فقط) 🪪' : 'لم يتم إرفاق الكارنيه ⚠️',
                    style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF059669),
                    side: const BorderSide(color: Color(0xFF059669)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                  icon: const Icon(Icons.chat_outlined, size: 16),
                  label: Text('واتساب', style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 12)),
                  onPressed: () => _openWhatsapp(student.whatsappNumber.isNotEmpty ? student.whatsappNumber : student.phoneNumber),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF2563EB),
                    side: const BorderSide(color: Color(0xFF2563EB)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                  icon: const Icon(Icons.phone_outlined, size: 16),
                  label: Text('اتصال', style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 12)),
                  onPressed: () => _callPhone(student.phoneNumber),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
