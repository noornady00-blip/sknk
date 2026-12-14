import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../core/models/user_model.dart';
import '../core/services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? get currentUser => _authService.currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  @visibleForTesting
  void setCurrentUserForTest(UserModel? user) {
    // ignore: invalid_use_of_visible_for_testing_member
    _authService.setCurrentUserForTest(user);
    notifyListeners();
  }

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => currentUser != null;
  bool get isProfileCompleted => currentUser?.profileCompleted ?? false;
  String? get role => currentUser?.role;

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();
    await _authService.loadSavedUser();
    _isLoading = false;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  String _formatFirebaseError(dynamic error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'user-not-found':
          return 'لا يوجد حساب مسجل بهذا البريد الإلكتروني. يرجى إنشاء حساب جديد.';
        case 'wrong-password':
        case 'invalid-credential':
          return 'بيانات الدخول غير صحيحة. يرجى التأكد من البريد الإلكتروني وكلمة المرور.';
        case 'email-already-in-use':
          return 'هذا البريد الإلكتروني مسجل بالفعل. يمكنك تسجيل الدخول مباشرة.';
        case 'invalid-email':
          return 'صيغة البريد الإلكتروني غير صالحة.';
        case 'weak-password':
          return 'كلمة المرور ضعيفة جداً. يجب أن تكون 6 أحرف على الأقل.';
        case 'user-disabled':
          return 'تم تعطيل هذا الحساب من قِبل إدارة النظام.';
        case 'too-many-requests':
          return 'تم حظر المحاولات مؤقتاً لكثرة المحاولات الخاطئة. يرجى الانتظار دقيقة ثم المحاولة مجدداً.';
        case 'network-request-failed':
          return 'فشل الاتصال بخوادم Firebase. يرجى التأكد من اتصالك بالإنترنت.';
        case 'popup-closed-by-user':
          return 'تم إغلاق نافذة تسجيل الدخول بـ Google.';
        case 'operation-not-allowed':
          return 'طريقة تسجيل الدخول هذه غير مفعلة في لوحة تحكم Firebase.';
        default:
          return error.message ??
              'حدث خطأ أثناء المصادقة عبر Firebase (${error.code})';
      }
    }
    return error.toString();
  }

  Future<bool> signInWithEmail(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _authService.signInWithEmail(email, password);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = _formatFirebaseError(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> signUpWithEmail(
    String email,
    String password,
    String name,
  ) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _authService.signUpWithEmail(email, password, name);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = _formatFirebaseError(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> signInWithGoogle() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final user = await _authService.signInWithGoogle();
      _isLoading = false;
      notifyListeners();
      return user != null;
    } catch (e) {
      _isLoading = false;
      _errorMessage = _formatFirebaseError(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> selectRole(String role) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _authService.selectRole(role);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e is StateError
          ? e.message
          : 'تعذر حفظ نوع الحساب. يرجى المحاولة مرة أخرى.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProfileImage(String? imageUrl) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _authService.updateProfileImage(imageUrl);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'حدث خطأ أثناء تحديث الصورة الشخصية.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> completeStudentProfile({
    required String name,
    required String phoneNumber,
    required String whatsappNumber,
    required String governorate,
    required String center,
    required String university,
    required String faculty,
    String? studentIdCardUrl,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _authService.completeStudentProfile(
        name: name,
        phoneNumber: phoneNumber,
        whatsappNumber: whatsappNumber,
        governorate: governorate,
        center: center,
        university: university,
        faculty: faculty,
        studentIdCardUrl: studentIdCardUrl,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e is StateError
          ? e.message
          : 'حدث خطأ أثناء حفظ البيانات في Firebase.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> completeOwnerProfile({
    required String name,
    required String phoneNumber,
    required String whatsappNumber,
    String? profileImageUrl,
    required String city,
    required String ownerType,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _authService.completeOwnerProfile(
        name: name,
        phoneNumber: phoneNumber,
        whatsappNumber: whatsappNumber,
        profileImageUrl: profileImageUrl,
        city: city,
        ownerType: ownerType,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e is StateError
          ? e.message
          : 'حدث خطأ أثناء حفظ البيانات في Firebase.';
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    notifyListeners();
  }

  Future<bool> deleteAccount() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _authService.deleteAccount();
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      if (e.code == 'requires-recent-login') {
        _errorMessage =
            'لأسباب أمنية، يرجى تسجيل الخروج ثم تسجيل الدخول مجدداً قبل حذف الحساب.';
      } else {
        _errorMessage = _formatFirebaseError(e);
      }
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'حدث خطأ أثناء حذف الحساب. يرجى المحاولة مرة أخرى.';
      notifyListeners();
      return false;
    }
  }
}
