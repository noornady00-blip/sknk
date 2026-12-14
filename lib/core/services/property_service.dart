import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/property_model.dart';
import 'firebase_service.dart';

class PropertyService {
  final FirebaseService _firebaseService = FirebaseService();
  List<PropertyModel> _cachedProperties = [];
  Set<String> _favoriteIds = {};
  String? _lastFirestoreError;

  static const String _localPropertiesKey = 'sknk_cached_properties';

  List<PropertyModel> get cachedProperties => _cachedProperties;
  Set<String> get favoriteIds => _favoriteIds;
  String? get lastFirestoreError => _lastFirestoreError;

  FirebaseFirestore? get _firestore =>
      _firebaseService.firestore ??
      (_firebaseService.isInitialized ? FirebaseFirestore.instance : null);

  Map<String, dynamic> _firestoreSafeMap(PropertyModel property) {
    final map = property.toMap();
    final List<String> safeImages = [];
    int totalInlineBytes = 0;

    // Reserve room for inline ownerTransferScreenshotUrl so total doc stays well under 1 MiB.
    final screenshot = map['ownerTransferScreenshotUrl'] as String?;
    if (screenshot != null &&
        screenshot.startsWith('data:') &&
        screenshot.length > 420000) {
      map['ownerTransferScreenshotUrl'] = 'uploaded_locally';
    }
    final int screenshotLen =
        (map['ownerTransferScreenshotUrl'] as String?)?.startsWith('data:') == true
            ? (map['ownerTransferScreenshotUrl'] as String).length
            : 0;
    final int imageBudget = (750000 - screenshotLen).clamp(150000, 650000);

    for (final img in property.images) {
      if (img.startsWith('data:')) {
        if (totalInlineBytes + img.length <= imageBudget) {
          safeImages.add(img);
          totalInlineBytes += img.length;
        }
      } else {
        safeImages.add(img);
      }
    }

    if (safeImages.isEmpty) {
      safeImages.add('assets/images/room_cozy.jpg');
    }

    map['images'] = safeImages;
    return map;
  }

  Future<void> init({String? ownerId, bool isAdmin = false}) async {
    await loadFavorites();
    await _loadLocalProperties();
    await fetchProperties(ownerId: ownerId, isAdmin: isAdmin);
  }

  Future<void> _loadLocalProperties() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_localPropertiesKey);
      if (raw != null && raw.isNotEmpty) {
        final List<dynamic> list = jsonDecode(raw) as List<dynamic>;
        _cachedProperties = list
            .map((e) {
              final map = Map<String, dynamic>.from(e as Map);
              return PropertyModel.fromMap(map, map['id'] ?? '');
            })
            .where((p) => p.id.isNotEmpty)
            .toList();
      }
    } catch (e) {
      debugPrint('Error loading local properties: $e');
    }
  }

  Future<void> _saveLocalProperties() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(
        _cachedProperties.map((p) {
          final m = p.toMap();
          m['id'] = p.id;
          return m;
        }).toList(),
      );
      await prefs.setString(_localPropertiesKey, encoded);
    } catch (e) {
      debugPrint('Error saving local properties: $e');
    }
  }

  Future<List<PropertyModel>> fetchProperties({
    String? ownerId,
    bool isAdmin = false,
  }) async {
    try {
      final firestore = _firestore;
      if (firestore != null) {
        final Map<String, PropertyModel> byId = {};

        if (isAdmin) {
          final snapshot = await firestore.collection('properties').get();
          for (final doc in snapshot.docs) {
            byId[doc.id] = PropertyModel.fromMap(doc.data(), doc.id);
          }
        } else {
          // Public/student/owner read: query active listings (matches strict Firestore rules)
          final activeSnap = await firestore
              .collection('properties')
              .where('status', isEqualTo: 'active')
              .get();
          for (final doc in activeSnap.docs) {
            byId[doc.id] = PropertyModel.fromMap(doc.data(), doc.id);
          }

          // Owners also fetch their own listings (including pending review units)
          if (ownerId != null && ownerId.isNotEmpty) {
            final ownedSnap = await firestore
                .collection('properties')
                .where('ownerId', isEqualTo: ownerId)
                .get();
            for (final doc in ownedSnap.docs) {
              byId[doc.id] = PropertyModel.fromMap(doc.data(), doc.id);
            }
          }
        }

        _lastFirestoreError = null;
        final remoteProps = byId.values.toList();

        // Only sync unsynced local properties that belong to the signed-in owner/admin
        final remoteIds = byId.keys.toSet();
        final unsyncedLocal = _cachedProperties.where((p) {
          if (remoteIds.contains(p.id)) return false;
          if (isAdmin) return true;
          return ownerId != null && ownerId.isNotEmpty && p.ownerId == ownerId;
        }).toList();

        for (final localProp in unsyncedLocal) {
          try {
            await firestore
                .collection('properties')
                .doc(localProp.id)
                .set(_firestoreSafeMap(localProp));
            remoteProps.insert(0, localProp);
          } catch (e) {
            debugPrint('Error syncing local property to Firestore: $e');
          }
        }

        remoteProps.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        _cachedProperties = remoteProps;
        await _saveLocalProperties();
        return _cachedProperties;
      }
    } catch (e) {
      _lastFirestoreError = e.toString();
      debugPrint('Error fetching properties from Firestore: $e');
    }

    return _cachedProperties;
  }

  Future<void> addProperty(PropertyModel property) async {
    _cachedProperties.removeWhere((p) => p.id == property.id);
    _cachedProperties.insert(0, property);
    await _saveLocalProperties();

    try {
      final firestore = _firestore;
      if (firestore != null) {
        await firestore
            .collection('properties')
            .doc(property.id)
            .set(_firestoreSafeMap(property));
        _lastFirestoreError = null;
      }
    } catch (e) {
      _lastFirestoreError = e.toString();
      debugPrint('Error adding property to Firestore: $e');
    }
  }

  Future<void> updateProperty(PropertyModel property) async {
    final index = _cachedProperties.indexWhere((p) => p.id == property.id);
    if (index != -1) {
      _cachedProperties[index] = property;
    } else {
      _cachedProperties.insert(0, property);
    }
    await _saveLocalProperties();

    try {
      final firestore = _firestore;
      if (firestore != null) {
        await firestore
            .collection('properties')
            .doc(property.id)
            .set(_firestoreSafeMap(property), SetOptions(merge: true));
        _lastFirestoreError = null;
      }
    } catch (e) {
      _lastFirestoreError = e.toString();
      debugPrint('Error updating property in Firestore: $e');
    }
  }

  Future<void> deleteProperty(String propertyId) async {
    _cachedProperties.removeWhere((p) => p.id == propertyId);
    await _saveLocalProperties();

    try {
      final firestore = _firestore;
      if (firestore != null) {
        await firestore.collection('properties').doc(propertyId).delete();
      }
    } catch (e) {
      debugPrint('Error deleting property from Firestore: $e');
    }
  }

  Future<void> loadFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList('sknk_favorites') ?? [];
      _favoriteIds = list.toSet();
    } catch (e) {
      debugPrint('Error loading favorites: $e');
    }
  }

  Future<bool> toggleFavorite(String propertyId) async {
    if (_favoriteIds.contains(propertyId)) {
      _favoriteIds.remove(propertyId);
    } else {
      _favoriteIds.add(propertyId);
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('sknk_favorites', _favoriteIds.toList());
    } catch (e) {
      debugPrint('Error saving favorite: $e');
    }
    return _favoriteIds.contains(propertyId);
  }

  bool isFavorite(String propertyId) {
    return _favoriteIds.contains(propertyId);
  }

  List<PropertyModel> getFavoriteProperties() {
    return _cachedProperties
        .where((p) => p.status == 'active' && _favoriteIds.contains(p.id))
        .toList();
  }

  List<PropertyModel> filterProperties({
    String? query,
    String? university,
    String? governorate,
    String? housingType,
    double? minPrice,
    double? maxPrice,
    List<String>? selectedAmenities,
  }) {
    return _cachedProperties.where((prop) {
      if (prop.status != 'active') return false;

      if (query != null && query.trim().isNotEmpty) {
        final q = query.toLowerCase().trim();
        final match = prop.title.toLowerCase().contains(q) ||
            prop.description.toLowerCase().contains(q) ||
            prop.district.toLowerCase().contains(q) ||
            prop.city.toLowerCase().contains(q) ||
            prop.nearestUniversity.toLowerCase().contains(q);
        if (!match) return false;
      }

      if (university != null && university.isNotEmpty && university != 'الكل') {
        if (!prop.nearestUniversity.contains(university)) return false;
      }

      if (governorate != null && governorate.isNotEmpty && governorate != 'الكل') {
        if (prop.governorate != governorate) return false;
      }

      if (housingType != null && housingType.isNotEmpty && housingType != 'الكل') {
        if (prop.housingType != housingType) return false;
      }

      if (minPrice != null && prop.priceMonthly < minPrice) return false;
      if (maxPrice != null && prop.priceMonthly > maxPrice) return false;

      if (selectedAmenities != null && selectedAmenities.isNotEmpty) {
        for (final amenity in selectedAmenities) {
          if (!prop.amenities.contains(amenity)) return false;
        }
      }

      return true;
    }).toList();
  }
}
