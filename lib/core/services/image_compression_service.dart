import 'dart:convert';
import 'dart:io' show gzip;
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

class ImageCompressionService {
  static final Map<String, Uint8List> _decompressedCache = {};

  /// Compresses and prepares an image from device for publishing.
  /// First attempts to upload to Firebase Storage with a short timeout;
  /// if unavailable, encodes safely as a compact Base64 data URI.
  static Future<String> processImage({
    required XFile file,
    required String propertyId,
  }) async {
    try {
      final Uint8List rawBytes = await file.readAsBytes();

      // Attempt 1: Upload directly to Firebase Storage (6s timeout to avoid hanging)
      try {
        final storage = FirebaseStorage.instance;
        final imageId = const Uuid().v4();
        final ref = storage.ref().child('properties/$propertyId/$imageId.jpg');

        final metadata = SettableMetadata(
          contentType: 'image/jpeg',
          customMetadata: {'propertyId': propertyId},
        );

        final uploadTask = await ref
            .putData(rawBytes, metadata)
            .timeout(const Duration(seconds: 6));
        if (uploadTask.state == TaskState.success) {
          final downloadUrl = await ref
              .getDownloadURL()
              .timeout(const Duration(seconds: 4));
          if (downloadUrl.isNotEmpty) {
            return downloadUrl;
          }
        }
      } catch (storageError) {
        debugPrint(
          'Firebase Storage upload failed (falling back to inline encoding): $storageError',
        );
      }

      // Attempt 2: Inline Base64 Data URI (avoid dart:io gzip on Web)
      late final String dataUri;
      if (kIsWeb) {
        final String base64Data = base64Encode(rawBytes);
        dataUri = 'data:image/jpeg;base64,$base64Data';
      } else {
        final List<int> compressedBytes = gzip.encode(rawBytes);
        final String base64Data = base64Encode(compressedBytes);
        dataUri = 'data:image/jpeg;gzip;base64,$base64Data';
      }

      // Cache raw bytes in memory for instant local rendering
      _decompressedCache[dataUri] = rawBytes;

      return dataUri;
    } catch (e) {
      debugPrint('Error processing and compressing image: $e');
      return file.path;
    }
  }

  /// Decompresses a GZIP-compressed or plain base64 data URI back into raw image bytes.
  static Uint8List? decompressImage(String dataUri) {
    if (_decompressedCache.containsKey(dataUri)) {
      return _decompressedCache[dataUri];
    }

    try {
      if (!kIsWeb &&
          (dataUri.startsWith('data:image/jpeg;gzip;base64,') ||
              dataUri.startsWith('data:image/png;gzip;base64,'))) {
        final commaIndex = dataUri.indexOf(',');
        if (commaIndex == -1) return null;
        final base64Str = dataUri.substring(commaIndex + 1);
        final compressedBytes = base64Decode(base64Str);
        final decompressed = gzip.decode(compressedBytes);
        final rawBytes = Uint8List.fromList(decompressed);
        _decompressedCache[dataUri] = rawBytes;
        return rawBytes;
      } else if (dataUri.startsWith('data:image/') &&
          dataUri.contains('base64,')) {
        final commaIndex = dataUri.indexOf(',');
        if (commaIndex == -1) return null;
        final base64Str = dataUri.substring(commaIndex + 1);
        final rawBytes = base64Decode(base64Str);
        _decompressedCache[dataUri] = rawBytes;
        return rawBytes;
      }
    } catch (e) {
      debugPrint('Error decompressing image: $e');
    }

    return null;
  }
}
