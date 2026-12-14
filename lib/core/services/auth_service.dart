import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'firebase_service.dart';

class AuthService {
  final FirebaseService _firebaseService = FirebaseService();
  GoogleSignIn? _googleSignIn;

  GoogleSignIn get _getGoogleSignIn {
    _googleSignIn ??= GoogleSignIn(
      scopes: ['email', 'profile'],
      serverClientId:
          '131636173239-c86cf4cnq7n1fh77bbo4hr13f721jami.apps.googleusercontent.com',
    );
    return _googleSignIn!;
  }

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  @visibleForTesting
  void setCurrentUserForTest(UserModel? user) {
    _currentUser = user;
  }

  static const String _activeSessionKey = 'saved_sknk_user';
  static String _profileCacheKey(String uid) => 'sknk_user_profile_$uid';

  FirebaseAuth? get _fbAuth =>
      _firebaseService.auth ??
      (_firebaseService.isInitialized ? FirebaseAuth.instance : null);

  FirebaseFirestore? get _firestore =>
      _firebaseService.firestore ??
      (_firebaseService.isInitialized ? FirebaseFirestore.instance : null);

  Future<void> loadSavedUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final fbAuth = _fbAuth;

      // When Firebase Auth is active, it is the single source of truth for
      // whether a session is valid. Clear any stale local session if signed out.
      if (fbAuth != null) {
        final fbUser = fbAuth.currentUser;
        if (fbUser == null) {
          await prefs.remove(_activeSessionKey);
          _currentUser = null;
          return;
        }

        final loaded = await _fetchOrRestoreUser(
          uid: fbUser.uid,
          email: fbUser.email ?? '',
          displayName: fbUser.displayName,
          photoUrl: fbUser.photoURL,
        );
        _currentUser = loaded;
        await _persistUser(_currentUser!);
        return;
      }

      // Offline / unit-test fallback (Firebase not initialized)
      final userJson = prefs.getString(_activeSessionKey);
      if (userJson != null) {
        final map = jsonDecode(userJson) as Map<String, dynamic>;
        _currentUser = UserModel.fromMap(map, map['uid'] ?? 'cached_user');
      } else {
        _currentUser = null;
      }
    } catch (e) {
      debugPrint('Error loading saved user: $e');
    }
  }

  /// Fetches user from Firestore first; if unavailable or missing, falls back
  /// to the permanent per-UID local cache before creating a fresh UserModel.
  Future<UserModel> _fetchOrRestoreUser({
    required String uid,
    required String email,
    String? displayName,
    String? photoUrl,
  }) async {
    final firestore = _firestore;
    final cleanEmail = email.trim();
    final lowerEmail = cleanEmail.toLowerCase();
    final isSuperAdmin = lowerEmail == UserModel.superAdminEmail;
    bool isListedAdmin = isSuperAdmin;
    UserModel? firestoreUser;

    if (firestore != null) {
      try {
        final doc = await firestore.collection('users').doc(uid).get();
        if (doc.exists && doc.data() != null) {
          firestoreUser = UserModel.fromMap(doc.data()!, uid);
        }
      } catch (e) {
        debugPrint('Firestore fetch user error: $e');
      }

      if (!isListedAdmin && lowerEmail.isNotEmpty) {
        try {
          final adminDoc =
              await firestore.collection('admins').doc(lowerEmail).get();
          if (adminDoc.exists) {
            isListedAdmin = true;
          }
        } catch (e) {
          debugPrint('Firestore admin lookup skipped: $e');
        }
      }
    }

    // Check permanent per-UID local cache
    UserModel? localUser;
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedJson = prefs.getString(_profileCacheKey(uid));
      if (cachedJson != null) {
        localUser = UserModel.fromMap(
          jsonDecode(cachedJson) as Map<String, dynamic>,
          uid,
        );
      }
    } catch (e) {
      debugPrint('Local profile cache read error: $e');
    }

    if (firestoreUser != null) {
      if (isListedAdmin && !firestoreUser.isAdmin) {
        firestoreUser = firestoreUser.copyWith(
          role: 'admin',
          profileCompleted: true,
        );
        await _saveUserToFirestore(firestoreUser);
      } else if (!firestoreUser.profileCompleted &&
          localUser != null &&
          localUser.profileCompleted) {
        // Only merge local completion if role does not conflict with Firestore
        final roleMatches = firestoreUser.role == null ||
            firestoreUser.role!.isEmpty ||
            firestoreUser.role == localUser.role;
        if (roleMatches) {
          final merged = localUser.copyWith(
            isVerified: firestoreUser.isVerified,
          );
          await _saveUserToFirestore(merged);
          return merged;
        }
      }
      return firestoreUser;
    }

    if (localUser != null) {
      final restored = isListedAdmin
          ? localUser.copyWith(role: 'admin', profileCompleted: true)
          : localUser.copyWith(isVerified: false);
      await _saveUserToFirestore(restored);
      return restored;
    }

    // Brand new user
    final newUser = UserModel(
      uid: uid,
      email: cleanEmail,
      name: (displayName != null && displayName.trim().isNotEmpty)
          ? displayName.trim()
          : (cleanEmail.contains('@')
                ? cleanEmail.split('@').first
                : 'مستخدم سكنك'),
      profileImageUrl: photoUrl,
      role: isListedAdmin ? 'admin' : null,
      profileCompleted: isListedAdmin,
    );
    await _saveUserToFirestore(newUser);
    return newUser;
  }

  Future<void> _persistUser(UserModel user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(user.toMap());
      await prefs.setString(_activeSessionKey, encoded);
      await prefs.setString(_profileCacheKey(user.uid), encoded);
    } catch (e) {
      debugPrint('Error persisting user: $e');
    }
  }

  // Real Firebase Email/Password Sign-In
  Future<UserModel> signInWithEmail(String email, String password) async {
    try {
      final fbAuth = _firebaseService.auth ?? FirebaseAuth.instance;
      final cred = await fbAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final fbUser = cred.user!;

      _currentUser = await _fetchOrRestoreUser(
        uid: fbUser.uid,
        email: fbUser.email ?? email.trim(),
        displayName: fbUser.displayName,
        photoUrl: fbUser.photoURL,
      );

      await _persistUser(_currentUser!);
      return _currentUser!;
    } catch (e) {
      debugPrint('Firebase Sign In Error: $e');
      rethrow;
    }
  }

  // Real Firebase Email/Password Registration
  Future<UserModel> signUpWithEmail(
    String email,
    String password,
    String name,
  ) async {
    try {
      final fbAuth = _firebaseService.auth ?? FirebaseAuth.instance;
      final cred = await fbAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await cred.user?.updateDisplayName(name);
      final uid = cred.user!.uid;

      final cleanEmail = email.trim();
      final lowerEmail = cleanEmail.toLowerCase();
      bool isListedAdmin = lowerEmail == UserModel.superAdminEmail;
      final firestore = _firestore;
      if (!isListedAdmin && firestore != null && lowerEmail.isNotEmpty) {
        try {
          final adminDoc =
              await firestore.collection('admins').doc(lowerEmail).get();
          if (adminDoc.exists) {
            isListedAdmin = true;
          }
        } catch (_) {}
      }

      _currentUser = UserModel(
        uid: uid,
        email: cleanEmail,
        name: name,
        role: isListedAdmin ? 'admin' : null,
        profileCompleted: isListedAdmin,
      );
      await _saveUserToFirestore(_currentUser!);
      await _persistUser(_currentUser!);
      return _currentUser!;
    } catch (e) {
      debugPrint('Firebase Sign Up Error: $e');
      rethrow;
    }
  }

  // Real Firebase Google Sign-In (Web Popup & Mobile Play Services)
  Future<UserModel?> signInWithGoogle() async {
    try {
      final fbAuth = _firebaseService.auth ?? FirebaseAuth.instance;
      UserCredential userCredential;

      if (kIsWeb) {
        final GoogleAuthProvider googleProvider = GoogleAuthProvider();
        googleProvider.addScope('email');
        googleProvider.addScope('profile');
        googleProvider.setCustomParameters({'prompt': 'select_account'});
        userCredential = await fbAuth.signInWithPopup(googleProvider);
      } else {
        final GoogleSignInAccount? googleUser = await _getGoogleSignIn.signIn();
        if (googleUser == null) return null;

        final GoogleSignInAuthentication googleAuth =
            await googleUser.authentication;
        final AuthCredential credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        userCredential = await fbAuth.signInWithCredential(credential);
      }

      final fbUser = userCredential.user;
      if (fbUser == null) return null;

      _currentUser = await _fetchOrRestoreUser(
        uid: fbUser.uid,
        email: fbUser.email ?? '',
        displayName: fbUser.displayName,
        photoUrl: fbUser.photoURL,
      );

      await _persistUser(_currentUser!);
      return _currentUser;
    } catch (e) {
      debugPrint('Firebase Google Sign-In Error: $e');
      rethrow;
    }
  }

  Future<void> selectRole(String role) async {
    if (_currentUser == null) return;
    if (role != 'student' && role != 'owner') {
      throw StateError('نوع الحساب غير صالح.');
    }
    if (_currentUser!.isAdmin) return;
    final existingRole = _currentUser!.role;
    if (existingRole != null &&
        existingRole.isNotEmpty &&
        existingRole != role) {
      throw StateError('لا يمكن تغيير نوع الحساب بعد اختياره.');
    }
    final updated = _currentUser!.copyWith(role: role);
    await _saveUserToFirestore(updated, rethrowOnPermissionDenied: true);
    _currentUser = updated;
    await _persistUser(_currentUser!);
  }

  Future<void> updateProfileImage(String? imageUrl) async {
    if (_currentUser == null) return;
    _currentUser = UserModel(
      uid: _currentUser!.uid,
      email: _currentUser!.email,
      name: _currentUser!.name,
      phoneNumber: _currentUser!.phoneNumber,
      whatsappNumber: _currentUser!.whatsappNumber,
      role: _currentUser!.role,
      profileCompleted: _currentUser!.profileCompleted,
      createdAt: _currentUser!.createdAt,
      governorate: _currentUser!.governorate,
      center: _currentUser!.center,
      university: _currentUser!.university,
      faculty: _currentUser!.faculty,
      studentIdCardUrl: _currentUser!.studentIdCardUrl,
      ownerType: _currentUser!.ownerType,
      profileImageUrl: imageUrl,
      city: _currentUser!.city,
      isVerified: _currentUser!.isVerified,
    );
    await _saveUserToFirestore(_currentUser!, rethrowOnPermissionDenied: true);
    await _persistUser(_currentUser!);
  }

  Future<void> completeStudentProfile({
    required String name,
    required String phoneNumber,
    required String whatsappNumber,
    required String governorate,
    required String center,
    required String university,
    required String faculty,
    String? studentIdCardUrl,
  }) async {
    if (_currentUser == null) {
      throw StateError('يرجى تسجيل الدخول أولاً.');
    }
    if (_currentUser!.isOwner && !_currentUser!.isAdmin) {
      throw StateError('حسابك مسجل كمالك ولا يمكن تحويله لحساب طالب.');
    }
    final updated = _currentUser!.copyWith(
      name: name,
      phoneNumber: phoneNumber,
      whatsappNumber: whatsappNumber,
      role: _currentUser!.isAdmin ? 'admin' : 'student',
      profileCompleted: true,
      governorate: governorate,
      center: center,
      university: university,
      faculty: faculty,
      studentIdCardUrl: studentIdCardUrl,
    );
    await _saveUserToFirestore(updated, rethrowOnPermissionDenied: true);
    _currentUser = updated;
    await _persistUser(_currentUser!);
  }

  Future<void> completeOwnerProfile({
    required String name,
    required String phoneNumber,
    required String whatsappNumber,
    String? profileImageUrl,
    required String city,
    required String ownerType,
  }) async {
    if (_currentUser == null) {
      throw StateError('يرجى تسجيل الدخول أولاً.');
    }
    if (_currentUser!.isStudent && !_currentUser!.isAdmin) {
      throw StateError('حسابك مسجل كطالب ولا يمكن تحويله لحساب مالك.');
    }
    final updated = _currentUser!.copyWith(
      name: name,
      phoneNumber: phoneNumber,
      whatsappNumber: whatsappNumber,
      profileImageUrl: profileImageUrl,
      city: city,
      ownerType: ownerType,
      role: _currentUser!.isAdmin ? 'admin' : 'owner',
      profileCompleted: true,
    );
    await _saveUserToFirestore(updated, rethrowOnPermissionDenied: true);
    _currentUser = updated;
    await _persistUser(_currentUser!);
  }

  Future<void> _saveUserToFirestore(
    UserModel user, {
    bool rethrowOnPermissionDenied = false,
  }) async {
    final firestore = _firestore;
    if (firestore == null) return;
    try {
      final map = user.toMap();

      // Guard against Firestore's 1 MiB document size limit if an inline
      // base64 image was larger than ~700 KB.
      final idCard = map['studentIdCardUrl'] as String?;
      if (idCard != null && idCard.startsWith('data:') && idCard.length > 700000) {
        map['studentIdCardUrl'] = 'uploaded_locally';
      }
      final avatar = map['profileImageUrl'] as String?;
      if (avatar != null && avatar.startsWith('data:') && avatar.length > 700000) {
        map.remove('profileImageUrl');
      }

      await firestore
          .collection('users')
          .doc(user.uid)
          .set(map, SetOptions(merge: true));
    } on FirebaseException catch (e) {
      debugPrint('Could not save user to Firestore (${e.code}): ${e.message}');
      if (rethrowOnPermissionDenied && e.code == 'permission-denied') {
        rethrow;
      }
    } catch (e) {
      debugPrint('Could not save user to Firestore: $e');
    }
  }

  Future<void> signOut() async {
    try {
      final fbAuth = _fbAuth;
      if (fbAuth != null) {
        await fbAuth.signOut();
      }
      if (!kIsWeb && _googleSignIn != null) {
        await _googleSignIn!.signOut();
      }
    } catch (e) {
      debugPrint('Error during sign out: $e');
    } finally {
      try {
        final prefs = await SharedPreferences.getInstance();
        // Only remove the active session marker; keep sknk_user_profile_<uid>
        // so account state is never lost even if offline or Firestore sync lagged.
        await prefs.remove(_activeSessionKey);
      } catch (_) {}
      _currentUser = null;
    }
  }

  /// Permanently deletes the user's Firebase Auth account, Firestore user document,
  /// owned properties, and local cached profile data.
  Future<void> deleteAccount() async {
    final fbAuth = _fbAuth;
    final fbUser = fbAuth?.currentUser;
    final uid = fbUser?.uid ?? _currentUser?.uid;

    // 1. Delete Firebase Auth account first so requires-recent-login is caught
    // before removing Firestore/local records.
    if (fbUser != null) {
      await fbUser.delete();
    }

    // 2. Delete Firestore user doc and any owned properties
    if (uid != null && uid.isNotEmpty) {
      try {
        final firestore = _firestore;
        if (firestore != null) {
          await firestore.collection('users').doc(uid).delete();

          final ownedProps = await firestore
              .collection('properties')
              .where('ownerId', isEqualTo: uid)
              .get();
          for (final doc in ownedProps.docs) {
            await doc.reference.delete();
          }
        }
      } catch (e) {
        debugPrint('Error cleaning up Firestore data on deleteAccount: $e');
      }

      // 3. Clear local session & cached profile
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove(_activeSessionKey);
        await prefs.remove(_profileCacheKey(uid));
      } catch (e) {
        debugPrint('Error clearing local prefs on deleteAccount: $e');
      }
    }

    if (!kIsWeb && _googleSignIn != null) {
      try {
        await _googleSignIn!.signOut();
      } catch (_) {}
    }

    _currentUser = null;
  }
}
