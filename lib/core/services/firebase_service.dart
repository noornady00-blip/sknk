import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../firebase_options.dart';
import '../models/property_model.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  FirebaseAuth? get auth => _isInitialized ? FirebaseAuth.instance : null;
  FirebaseFirestore? get firestore =>
      _isInitialized ? FirebaseFirestore.instance : null;

  Future<void> init() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
      _isInitialized = true;
      debugPrint('Firebase initialized successfully for Sknk');
    } catch (e) {
      debugPrint('Firebase initialization warning: $e');
      _isInitialized = false;
    }
  }

  static List<PropertyModel> getInitialProperties() {
    return const [];
  }
}
