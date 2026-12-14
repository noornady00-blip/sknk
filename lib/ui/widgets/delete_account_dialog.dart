import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/property_provider.dart';
import '../../providers/viewing_provider.dart';
import '../screens/auth/login_screen.dart';

/// Prompts the user to confirm permanent account deletion, executes deletion,
/// and routes back to LoginScreen on success.
Future<void> showDeleteAccountDialog(BuildContext context) async {
  final confirm = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: Color(0xFFFFE4E6),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.delete_forever_rounded,
              color: Color(0xFFE11D48),
              size: 22,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'حذف الحساب نهائياً',
              style: GoogleFonts.cairo(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: AppColors.dark,
              ),
            ),
          ),
        ],
      ),
      content: Text(
        'هل أنت متأكد من رغبتك في حذف حسابك نهائياً؟ سيتم مسح بياناتك الشخصية ولا يمكن التراجع عن هذا الإجراء.',
        style: GoogleFonts.cairo(
          fontSize: 13.5,
          color: AppColors.textMuted,
          height: 1.5,
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(
            'إلغاء',
            style: GoogleFonts.cairo(
              color: AppColors.textMuted,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFE11D48),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(
            'نعم، احذف حسابي',
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    ),
  );

  if (confirm != true || !context.mounted) return;

  final auth = Provider.of<AuthProvider>(context, listen: false);
  final propProvider = Provider.of<PropertyProvider>(context, listen: false);
  final viewingProvider =
      Provider.of<ViewingProvider?>(context, listen: false);
  final ok = await auth.deleteAccount();

  if (!context.mounted) return;

  if (ok) {
    viewingProvider?.clear();
    await propProvider.refreshForUser(null);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم حذف حسابك نهائياً بنجاح', style: GoogleFonts.cairo()),
        backgroundColor: AppColors.dark,
      ),
    );
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          auth.errorMessage ?? 'تعذر حذف الحساب',
          style: GoogleFonts.cairo(),
        ),
        backgroundColor: AppColors.error,
      ),
    );
  }
}
