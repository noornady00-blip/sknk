import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/services/image_compression_service.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/auth_provider.dart';

/// Shows a clean bottom sheet allowing the user to pick a profile photo
/// from gallery, camera, or remove their existing photo.
///
/// When [saveDirectlyToProfile] is true (default), updates [AuthProvider] immediately.
/// When [saveDirectlyToProfile] is false, passes the result to [onImagePicked] as well
/// (useful during onboarding before submitting the whole profile form).
Future<void> showProfilePhotoPickerSheet(
  BuildContext context, {
  required ValueChanged<bool> onLoadingChanged,
  bool saveDirectlyToProfile = true,
  String? currentImageUrl,
  ValueChanged<String?>? onImagePicked,
}) async {
  final auth = Provider.of<AuthProvider>(context, listen: false);
  final user = auth.currentUser;
  if (saveDirectlyToProfile && user == null) return;

  final effectiveCurrentPhoto = currentImageUrl ?? user?.profileImageUrl;
  final hasPhoto =
  effectiveCurrentPhoto != null && effectiveCurrentPhoto.trim().isNotEmpty;

  final action = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.cardBorder,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'اختيار الصورة الشخصية',
              style: GoogleFonts.cairo(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 14),
            _buildSheetOption(
              icon: Icons.photo_library_outlined,
              title: 'اختيار من المعرض',
              onTap: () => Navigator.of(ctx).pop('gallery'),
            ),
            const SizedBox(height: 8),
            _buildSheetOption(
              icon: Icons.camera_alt_outlined,
              title: 'التقاط صورة بالكاميرا',
              onTap: () => Navigator.of(ctx).pop('camera'),
            ),
            if (hasPhoto) ...[
              const SizedBox(height: 8),
              _buildSheetOption(
                icon: Icons.delete_outline_rounded,
                title: 'حذف الصورة الحالية',
                isDestructive: true,
                onTap: () => Navigator.of(ctx).pop('remove'),
              ),
            ],
          ],
        ),
      ),
    ),
  );

  if (action == null || !context.mounted) return;

  if (action == 'remove') {
    onLoadingChanged(true);
    bool ok = true;
    if (user != null) {
      ok = await auth.updateProfileImage(null);
    }
    onImagePicked?.call(null);
    onLoadingChanged(false);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ok ? 'تم حذف الصورة الشخصية' : 'تعذر حذف الصورة',
            style: GoogleFonts.cairo(),
          ),
          backgroundColor: ok ? AppColors.dark : AppColors.error,
        ),
      );
    }
    return;
  }

  final picker = ImagePicker();
  try {
    final XFile? picked = await picker.pickImage(
      source: action == 'camera' ? ImageSource.camera : ImageSource.gallery,
      imageQuality: 55,
      maxWidth: 600,
    );
    if (picked == null || !context.mounted) return;

    onLoadingChanged(true);
    final processedUrl = await ImageCompressionService.processImage(
      file: picked,
      propertyId: 'profile_${user?.uid ?? 'owner'}',
    );
    onImagePicked?.call(processedUrl);

    bool ok = true;
    if (saveDirectlyToProfile && user != null) {
      ok = await auth.updateProfileImage(processedUrl);
    }
    onLoadingChanged(false);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ok ? 'تم اختيار الصورة الشخصية بنجاح' : 'تعذر حفظ الصورة الشخصية',
            style: GoogleFonts.cairo(),
          ),
          backgroundColor: ok ? const Color(0xFF166534) : AppColors.error,
        ),
      );
    }
  } catch (_) {
    onLoadingChanged(false);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'تعذر الوصول إلى الصور، يرجى المحاولة مرة أخرى',
            style: GoogleFonts.cairo(),
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
}

Widget _buildSheetOption({
  required IconData icon,
  required String title,
  required VoidCallback onTap,
  bool isDestructive = false,
}) {
  final color = isDestructive ? const Color(0xFFE11D48) : AppColors.dark;
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(14),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: isDestructive ? const Color(0xFFFFF1F2) : AppColors.cardSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDestructive ? const Color(0xFFFECDD3) : AppColors.cardBorder,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Text(
            title,
            style: GoogleFonts.cairo(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    ),
  );
}
