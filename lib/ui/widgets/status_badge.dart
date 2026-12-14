import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color text;
    String label;

    switch (status) {
      case 'pending':
        bg = const Color(0xFFFEF3C7);
        text = const Color(0xFF92400E);
        label = 'قيد المراجعة';
        break;
      case 'accepted':
      case 'approved':
        bg = const Color(0xFFDCFCE7);
        text = const Color(0xFF166534);
        label = 'حجز مؤكد';
        break;
      case 'rejected':
        bg = const Color(0xFFFFE4E6);
        text = const Color(0xFF9F1239);
        label = 'مرفوض';
        break;
      case 'refunded':
        bg = const Color(0xFFEDE7F6);
        text = const Color(0xFF6B21A8);
        label = 'مسترد';
        break;
      case 'completed':
        bg = const Color(0xFFE8E2F8);
        text = const Color(0xFF4C1D95);
        label = 'تم الاتفاق النهائي';
        break;
      case 'paid':
        bg = const Color(0xFFDCFCE7);
        text = const Color(0xFF166534);
        label = 'مدفوعة';
        break;
      case 'under_review':
        bg = const Color(0xFFEDE7F6);
        text = const Color(0xFF512DA8);
        label = 'قيد الفحص';
        break;
      case 'active':
        bg = const Color(0xFFE2F73C);
        text = const Color(0xFF282333);
        label = 'نشط';
        break;
      case 'inactive':
        bg = const Color(0xFFF3F4F6);
        text = const Color(0xFF6B7280);
        label = 'متوقف';
        break;
      default:
        bg = const Color(0xFFF4F3F8);
        text = const Color(0xFF282333);
        label = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: GoogleFonts.cairo(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: text,
        ),
      ),
    );
  }
}
