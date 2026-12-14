import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/services/image_compression_service.dart';
import '../../core/theme/app_colors.dart';

class SknkUserAvatar extends StatelessWidget {
  final String? imageUrl;
  final String userName;
  final double radius;
  final VoidCallback? onEditTap;
  final bool isUploading;

  const SknkUserAvatar({
    super.key,
    required this.imageUrl,
    required this.userName,
    this.radius = 48,
    this.onEditTap,
    this.isUploading = false,
  });

  @override
  Widget build(BuildContext context) {
    final size = radius * 2;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        GestureDetector(
          onTap: isUploading ? null : onEditTap,
          child: Container(
            width: size,
            height: size,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: AppColors.lime, width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: AppColors.dark.withValues(alpha: 0.08),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipOval(
              child: isUploading
                  ? Container(
                      color: AppColors.cardSoft,
                      child: const Center(
                        child: SizedBox(
                          width: 26,
                          height: 26,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: AppColors.dark,
                          ),
                        ),
                      ),
                    )
                  : _buildImageContent(),
            ),
          ),
        ),
        if (onEditTap != null)
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: isUploading ? null : onEditTap,
              child: Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AppColors.dark,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(
                  Icons.camera_alt_rounded,
                  color: Colors.white,
                  size: 14,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildImageContent() {
    final path = imageUrl?.trim() ?? '';
    if (path.isEmpty) {
      return _buildInitialsFallback();
    }

    if (path.startsWith('data:image/')) {
      final bytes = ImageCompressionService.decompressImage(path);
      if (bytes != null) {
        return Image.memory(
          bytes,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _buildInitialsFallback(),
        );
      }
    }

    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return Container(
            color: AppColors.cardSoft,
            child: const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.dark,
                ),
              ),
            ),
          );
        },
        errorBuilder: (_, _, _) => _buildInitialsFallback(),
      );
    }

    if (!kIsWeb &&
        (path.startsWith('/') || (path.length > 2 && path[1] == ':'))) {
      final file = File(path);
      if (file.existsSync()) {
        return Image.file(
          file,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _buildInitialsFallback(),
        );
      }
    }

    return _buildInitialsFallback();
  }

  Widget _buildInitialsFallback() {
    final trimmed = userName.trim();
    final initial = trimmed.isNotEmpty ? trimmed.characters.first.toUpperCase() : '';
    return Container(
      color: AppColors.cardSoft,
      child: Center(
        child: initial.isNotEmpty
            ? Text(
                initial,
                style: GoogleFonts.cairo(
                  fontSize: radius * 0.68,
                  fontWeight: FontWeight.w800,
                  color: AppColors.dark,
                ),
              )
            : Icon(
                Icons.person_rounded,
                color: AppColors.dark,
                size: radius * 0.9,
              ),
      ),
    );
  }
}
