import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/viewing_model.dart';
import 'firebase_service.dart';

class ViewingService {
  final FirebaseService _firebaseService = FirebaseService();
  List<ViewingModel> _cachedViewings = [];

  static const String _localViewingsKey = 'sknk_cached_viewings';

  List<ViewingModel> get cachedViewings => _cachedViewings;

  FirebaseFirestore? get _firestore =>
      _firebaseService.firestore ??
      (_firebaseService.isInitialized ? FirebaseFirestore.instance : null);

  Map<String, dynamic> _firestoreSafeMap(ViewingModel viewing) {
    final map = viewing.toMap();
    // Guard against Firestore's 1 MiB document size limit when inline base64 images are used.
    final propImg = map['propertyImage'] as String?;
    if (propImg != null && propImg.startsWith('data:') && propImg.length > 100000) {
      map['propertyImage'] = '';
    }
    final screenshot = map['transferScreenshotUrl'] as String?;
    if (screenshot != null &&
        screenshot.startsWith('data:') &&
        screenshot.length > 400000) {
      map['transferScreenshotUrl'] = 'uploaded_locally';
    }
    final idCard = map['studentIdCardUrl'] as String?;
    if (idCard != null && idCard.startsWith('data:') && idCard.length > 400000) {
      map['studentIdCardUrl'] = 'uploaded_locally';
    }
    return map;
  }

  Future<void> _loadLocalViewings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_localViewingsKey);
      if (raw != null && raw.isNotEmpty) {
        final List<dynamic> list = jsonDecode(raw) as List<dynamic>;
        _cachedViewings = list
            .map((e) {
              final map = Map<String, dynamic>.from(e as Map);
              return ViewingModel.fromMap(map, map['id'] ?? '');
            })
            .where((v) => v.id.isNotEmpty)
            .toList();
      }
    } catch (e) {
      debugPrint('Error loading local viewings: $e');
    }
  }

  Future<void> _saveLocalViewings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(
        _cachedViewings.map((v) {
          final m = v.toMap();
          m['id'] = v.id;
          return m;
        }).toList(),
      );
      await prefs.setString(_localViewingsKey, encoded);
    } catch (e) {
      debugPrint('Error saving local viewings: $e');
    }
  }

  Future<void> requestViewing(ViewingModel viewing) async {
    await _loadLocalViewings();
    _cachedViewings.removeWhere((v) => v.id == viewing.id);
    _cachedViewings.insert(0, viewing);
    await _saveLocalViewings();

    try {
      final firestore = _firestore;
      if (firestore != null) {
        await firestore
            .collection('viewings')
            .doc(viewing.id)
            .set(_firestoreSafeMap(viewing));
      }
    } catch (e) {
      debugPrint('Error saving viewing to Firestore: $e');
    }
  }

  Future<List<ViewingModel>> fetchViewingsForUser(
    String userId,
    bool isOwner,
  ) async {
    await _loadLocalViewings();
    try {
      final firestore = _firestore;
      if (firestore != null) {
        final field = isOwner ? 'ownerId' : 'studentId';
        final snapshot = await firestore
            .collection('viewings')
            .where(field, isEqualTo: userId)
            .get();

        final list = snapshot.docs
            .map((d) => ViewingModel.fromMap(d.data(), d.id))
            .toList();

        // Merge unsynced local items for students only (owners never create viewings)
        if (!isOwner) {
          final remoteIds = list.map((v) => v.id).toSet();
          final localUserItems = _cachedViewings.where(
            (v) => v.studentId == userId && !remoteIds.contains(v.id),
          );
          for (final localItem in localUserItems) {
            try {
              await firestore
                  .collection('viewings')
                  .doc(localItem.id)
                  .set(_firestoreSafeMap(localItem));
              list.insert(0, localItem);
            } catch (_) {}
          }
        }
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        _cachedViewings = list;
        return list;
      }
    } catch (e) {
      debugPrint('Error fetching viewings: $e');
    }

    return _cachedViewings
        .where((v) => isOwner ? v.ownerId == userId : v.studentId == userId)
        .toList();
  }

  Future<void> updateViewingStatus(String viewingId, String status) async {
    await _loadLocalViewings();
    final index = _cachedViewings.indexWhere((v) => v.id == viewingId);
    if (index != -1) {
      _cachedViewings[index] = _cachedViewings[index].copyWith(status: status);
      await _saveLocalViewings();
    }

    try {
      final firestore = _firestore;
      if (firestore != null) {
        await firestore
            .collection('viewings')
            .doc(viewingId)
            .set({'status': status}, SetOptions(merge: true));
      }
    } catch (e) {
      debugPrint('Error updating viewing in Firestore: $e');
    }
  }

  Future<List<ViewingModel>> fetchAllViewingsForAdmin() async {
    await _loadLocalViewings();
    try {
      final firestore = _firestore;
      if (firestore != null) {
        final snapshot = await firestore.collection('viewings').get();
        final list = snapshot.docs
            .map((d) => ViewingModel.fromMap(d.data(), d.id))
            .toList();

        final remoteIds = list.map((v) => v.id).toSet();
        final unsyncedLocal = _cachedViewings
            .where((v) => !remoteIds.contains(v.id))
            .toList();

        for (final localItem in unsyncedLocal) {
          try {
            await firestore
                .collection('viewings')
                .doc(localItem.id)
                .set(_firestoreSafeMap(localItem));
          } catch (_) {}
          list.insert(0, localItem);
        }

        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        _cachedViewings = list;
        await _saveLocalViewings();
        return list;
      }
    } catch (e) {
      debugPrint('Error fetching all viewings for admin: $e');
    }
    return _cachedViewings;
  }
}
