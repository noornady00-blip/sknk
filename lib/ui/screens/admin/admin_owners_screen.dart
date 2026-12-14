import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/models/user_model.dart';
import '../../../core/services/admin_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../widgets/role_guard.dart';

class AdminOwnersScreen extends StatefulWidget {
  const AdminOwnersScreen({super.key});

  @override
  State<AdminOwnersScreen> createState() => _AdminOwnersScreenState();
}

class _AdminOwnersScreenState extends State<AdminOwnersScreen> {
  final AdminService _adminService = AdminService();
  final TextEditingController _searchController = TextEditingController();

  List<UserModel> _allOwners = [];
  List<UserModel> _filteredOwners = [];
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
    final list = await _adminService.fetchOwners();
    if (mounted) {
      setState(() {
        _allOwners = list;
        _filterList(_searchController.text);
        _isLoading = false;
      });
    }
  }

  void _filterList(String query) {
    if (query.trim().isEmpty) {
      _filteredOwners = List.from(_allOwners);
    } else {
      final q = query.toLowerCase().trim();
      _filteredOwners = _allOwners.where((u) {
        return u.name.toLowerCase().contains(q) ||
            u.email.toLowerCase().contains(q) ||
            u.phoneNumber.contains(q) ||
            (u.governorate?.toLowerCase().contains(q) ?? false) ||
            (u.city?.toLowerCase().contains(q) ?? false);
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
    final uri = Uri.parse(
      'https://wa.me/2$cleanPhone?text=مرحبًا بك من إدارة منصة سكنك للملاك',
    );
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {}
  }

  Future<void> _toggleVerification(UserModel owner) async {
    final updated = await _adminService.toggleOwnerVerification(
      owner.uid,
      owner.isVerified,
    );
    _load();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            updated ? 'تم توثيق حساب المالك بنجاح ✔' : 'تم إلغاء توثيق الحساب',
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
          ),
          backgroundColor: updated ? const Color(0xFF166534) : AppColors.dark,
        ),
      );
    }
  }

  void _confirmDeleteUser(UserModel user) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text(
          'حذف حساب المالك',
          style: GoogleFonts.cairo(
            fontWeight: FontWeight.bold,
            color: const Color(0xFFE53935),
          ),
        ),
        content: Text(
          'هل أنت متأكد من رغبتك في حذف حساب المالك "${user.name}"؟ سيتم حذف عقاراته المرتبطة.',
          style: GoogleFonts.cairo(fontSize: 13.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'إلغاء',
              style: GoogleFonts.cairo(color: AppColors.textMuted),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE53935),
            ),
            onPressed: () async {
              Navigator.of(ctx).pop();
              await _adminService.deleteUser(user.uid);
              _load();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'تم حذف حساب المالك بنجاح',
                      style: GoogleFonts.cairo(),
                    ),
                  ),
                );
              }
            },
            child: Text(
              'حذف',
              style: GoogleFonts.cairo(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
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
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_forward_ios,
              color: AppColors.dark,
              size: 18,
            ),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            'إدارة الملاك والعقارات (${_allOwners.length})',
            style: GoogleFonts.cairo(
              fontWeight: FontWeight.bold,
              fontSize: 17,
              color: AppColors.dark,
            ),
          ),
          centerTitle: true,
        ),
        body: Column(
          children: [
            // Search Input
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: TextField(
                controller: _searchController,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                onChanged: (val) => setState(() => _filterList(val)),
                decoration: InputDecoration(
                  hintText: 'ابحث باسم المالك، المحافظة، الهاتف أو الإيميل...',
                  hintTextDirection: TextDirection.rtl,
                  hintStyle: GoogleFonts.cairo(
                    fontSize: 12.5,
                    color: AppColors.textPlaceholder,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.dark,
                    size: 20,
                  ),
                  filled: true,
                  fillColor: AppColors.cardSoft,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.cardBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.cardBorder),
                  ),
                ),
              ),
            ),

            // Owners List
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.dark),
                    )
                  : _filteredOwners.isEmpty
                  ? Center(
                      child: Text(
                        'لا يوجد ملاك مسجلين حالياً في قاعدة البيانات',
                        style: GoogleFonts.cairo(
                          fontSize: 13,
                          color: AppColors.textMuted,
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      color: AppColors.dark,
                      onRefresh: _load,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _filteredOwners.length,
                        itemBuilder: (context, index) {
                          final owner = _filteredOwners[index];
                          return _buildOwnerCard(owner);
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOwnerCard(UserModel owner) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardSoft,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: Colors.white,
                child: Text(
                  owner.name.isNotEmpty ? owner.name[0] : 'م',
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppColors.dark,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          owner.name,
                          style: GoogleFonts.cairo(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: AppColors.dark,
                          ),
                        ),
                        if (owner.isVerified) ...[
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.verified,
                            size: 14,
                            color: Color(0xFF166534),
                          ),
                        ],
                      ],
                    ),
                    Text(
                      owner.email,
                      style: GoogleFonts.cairo(
                        fontSize: 11.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.delete_outline,
                  color: Color(0xFFE11D48),
                  size: 20,
                ),
                onPressed: () => _confirmDeleteUser(owner),
              ),
            ],
          ),
          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'الصفة: ${owner.ownerType ?? "مالك أصلي"}',
                style: GoogleFonts.cairo(
                  fontSize: 11.5,
                  color: AppColors.textMuted,
                ),
              ),
              Text(
                'المدينة: ${owner.city ?? "المنيا"}',
                style: GoogleFonts.cairo(
                  fontSize: 11.5,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Verification Action
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: owner.isVerified
                        ? const Color(0xFFDCFCE7)
                        : AppColors.dark,
                    foregroundColor: owner.isVerified
                        ? const Color(0xFF166534)
                        : Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                  onPressed: () => _toggleVerification(owner),
                  icon: Icon(
                    owner.isVerified
                        ? Icons.check_circle
                        : Icons.verified_outlined,
                    size: 16,
                  ),
                  label: Text(
                    owner.isVerified
                        ? 'مالك موثق معتمد'
                        : 'اعتماد وتوثيق المالك',
                    style: GoogleFonts.cairo(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: AppColors.cardBorder),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 6),
                  ),
                  onPressed: () => _openWhatsapp(
                    owner.whatsappNumber.isNotEmpty
                        ? owner.whatsappNumber
                        : owner.phoneNumber,
                  ),
                  icon: const Icon(
                    Icons.chat,
                    size: 15,
                    color: Color(0xFF25D366),
                  ),
                  label: Text(
                    'واتساب',
                    style: GoogleFonts.cairo(
                      fontSize: 11.5,
                      color: AppColors.dark,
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
                    side: const BorderSide(color: AppColors.cardBorder),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 6),
                  ),
                  onPressed: () => _callPhone(owner.phoneNumber),
                  icon: const Icon(
                    Icons.phone,
                    size: 15,
                    color: AppColors.dark,
                  ),
                  label: Text(
                    'اتصال',
                    style: GoogleFonts.cairo(
                      fontSize: 11.5,
                      color: AppColors.dark,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
