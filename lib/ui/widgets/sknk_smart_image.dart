import 'dart:io';
import 'package:flutter/material.dart';
import '../../core/services/image_compression_service.dart';

class SknkSmartImage extends StatelessWidget {
  final String imagePath;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Widget? placeholder;

  const SknkSmartImage({
    super.key,
    required this.imagePath,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.placeholder,
  });

  @override
  Widget build(BuildContext context) {
    if (imagePath.isEmpty ||
        imagePath.contains('file_000000007c748210865321fa1ba2afc8') ||
        imagePath.contains('logo.jpg')) {
      return _buildFallback();
    }

    // 1. Compressed Base64 GZIP Data URI
    if (imagePath.startsWith('data:image/')) {
      final bytes = ImageCompressionService.decompressImage(imagePath);
      if (bytes != null) {
        return Image.memory(
          bytes,
          fit: fit,
          width: width,
          height: height,
          errorBuilder: (_, _, _) => _buildFallback(),
        );
      }
    }

    // 2. Network URL
    if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
      return Image.network(
        imagePath,
        fit: fit,
        width: width,
        height: height,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return placeholder ??
              Container(
                width: width,
                height: height,
                color: const Color(0xFFF3ECE0),
                child: const Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF8A1526),
                    ),
                  ),
                ),
              );
        },
        errorBuilder: (_, _, _) => _buildFallback(),
      );
    }

    // 3. Local Device File
    if (imagePath.startsWith('/') ||
        (imagePath.length > 2 && imagePath[1] == ':')) {
      final file = File(imagePath);
      if (file.existsSync()) {
        return Image.file(
          file,
          fit: fit,
          width: width,
          height: height,
          errorBuilder: (_, _, _) => _buildFallback(),
        );
      }
    }

    // 4. Flutter Asset
    return Image.asset(
      imagePath,
      fit: fit,
      width: width,
      height: height,
      errorBuilder: (_, _, _) => _buildFallback(),
    );
  }

  Widget _buildFallback() {
    return placeholder ??
        Container(
          width: width,
          height: height,
          color: const Color(0xFFF4F3F8),
          child: const Center(
            child: Icon(
              Icons.apartment_rounded,
              color: Color(0xFF9B96A8),
              size: 36,
            ),
          ),
        );
  }
}
