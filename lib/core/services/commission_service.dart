import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/property_model.dart';
import 'firebase_service.dart';

class CommissionService with ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();

  static const double defaultOwnerPercent = 10.0;
  static const double defaultStudentPercent = 5.0;
  static const String defaultWalletNumber = '01037864619';

  double _ownerCommissionPercent = defaultOwnerPercent;
  double _studentCommissionPercent = defaultStudentPercent;
  double _platformDepositAmount = 0.0;
  bool _isOwnerFree = false;
  bool _isStudentFree = false;
  String _paymentWalletNumber = defaultWalletNumber;
  bool _isLoaded = false;

  double get ownerCommissionPercent => _ownerCommissionPercent;
  double get studentCommissionPercent => _studentCommissionPercent;
  double get platformDepositAmount => _platformDepositAmount;
  bool get isOwnerFree => _isOwnerFree;
  bool get isStudentFree => _isStudentFree;
  bool get isAllFree => _isOwnerFree && _isStudentFree;
  bool get isAnyFree => _isOwnerFree || _isStudentFree;
  String get paymentWalletNumber => _paymentWalletNumber;
  bool get isLoaded => _isLoaded;

  double effectiveStudentPercent(PropertyModel property) =>
      property.studentCommissionPercent ?? _studentCommissionPercent;

  double effectiveOwnerPercent(PropertyModel property) =>
      property.ownerCommissionPercent ?? _ownerCommissionPercent;

  bool isPropertyFreeForStudent(PropertyModel property) =>
      _isStudentFree || property.isStudentFeeFree;

  bool isPropertyFreeForOwner(PropertyModel property) =>
      _isOwnerFree || property.isOwnerFeeFree;

  bool isPropertyFreeBadgeVisible(PropertyModel property) =>
      isPropertyFreeForOwner(property) || isPropertyFreeForStudent(property);

  double calculateStudentDeposit(PropertyModel property) {
    if (isPropertyFreeForStudent(property)) return 0.0;
    return computeAmount(
      property.priceMonthly,
      effectiveStudentPercent(property),
    );
  }

  double calculateOwnerFee(PropertyModel property) {
    if (isPropertyFreeForOwner(property)) return 0.0;
    return computeAmount(
      property.priceMonthly,
      effectiveOwnerPercent(property),
    );
  }

  double calculateOwnerFeeForRent(double monthlyRent) {
    if (_isOwnerFree) return 0.0;
    return computeAmount(monthlyRent, _ownerCommissionPercent);
  }

  static double computeAmount(double monthlyRent, double percent) {
    if (monthlyRent <= 0 || percent <= 0) return 0.0;
    return (monthlyRent * (percent / 100.0)).roundToDouble();
  }

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _ownerCommissionPercent =
          prefs.getDouble('sknk_owner_commission') ?? defaultOwnerPercent;
      _studentCommissionPercent =
          prefs.getDouble('sknk_student_commission') ?? defaultStudentPercent;
      _platformDepositAmount =
          prefs.getDouble('sknk_platform_deposit') ?? 0.0;
      _isOwnerFree = prefs.getBool('sknk_is_owner_free') ?? false;
      _isStudentFree = prefs.getBool('sknk_is_student_free') ?? false;
      final savedWallet = prefs.getString('sknk_payment_wallet');
      if (savedWallet != null && savedWallet.trim().isNotEmpty) {
        _paymentWalletNumber = savedWallet.trim();
      }

      final firestore = _firebaseService.firestore;
      if (firestore != null) {
        final doc = await firestore
            .collection('settings')
            .doc('commission')
            .get();
        if (doc.exists && doc.data() != null) {
          final data = doc.data()!;
          if (data['ownerPercent'] != null) {
            _ownerCommissionPercent = (data['ownerPercent'] as num).toDouble();
          }
          if (data['studentPercent'] != null) {
            _studentCommissionPercent =
                (data['studentPercent'] as num).toDouble();
          }
          if (data['platformDepositAmount'] != null) {
            _platformDepositAmount =
                (data['platformDepositAmount'] as num).toDouble();
          }
          if (data['isOwnerFree'] != null) {
            _isOwnerFree = data['isOwnerFree'] == true;
          }
          if (data['isStudentFree'] != null) {
            _isStudentFree = data['isStudentFree'] == true;
          }
          if (data['paymentWalletNumber'] != null &&
              data['paymentWalletNumber'].toString().trim().isNotEmpty) {
            _paymentWalletNumber = data['paymentWalletNumber'].toString().trim();
          }

          await prefs.setDouble(
            'sknk_owner_commission',
            _ownerCommissionPercent,
          );
          await prefs.setDouble(
            'sknk_student_commission',
            _studentCommissionPercent,
          );
          await prefs.setDouble(
            'sknk_platform_deposit',
            _platformDepositAmount,
          );
          await prefs.setBool('sknk_is_owner_free', _isOwnerFree);
          await prefs.setBool('sknk_is_student_free', _isStudentFree);
          await prefs.setString('sknk_payment_wallet', _paymentWalletNumber);
        }
      }
    } catch (e) {
      debugPrint('Error initializing CommissionService: $e');
    }
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> updateCommissions({
    required double ownerPercent,
    required double studentPercent,
    double? platformDepositAmount,
    bool? isOwnerFree,
    bool? isStudentFree,
    String? paymentWalletNumber,
  }) async {
    _ownerCommissionPercent = ownerPercent;
    _studentCommissionPercent = studentPercent;
    if (platformDepositAmount != null) {
      _platformDepositAmount = platformDepositAmount;
    }
    if (isOwnerFree != null) {
      _isOwnerFree = isOwnerFree;
    }
    if (isStudentFree != null) {
      _isStudentFree = isStudentFree;
    }
    if (paymentWalletNumber != null && paymentWalletNumber.trim().isNotEmpty) {
      _paymentWalletNumber = paymentWalletNumber.trim();
    }
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('sknk_owner_commission', _ownerCommissionPercent);
      await prefs.setDouble(
        'sknk_student_commission',
        _studentCommissionPercent,
      );
      await prefs.setDouble('sknk_platform_deposit', _platformDepositAmount);
      await prefs.setBool('sknk_is_owner_free', _isOwnerFree);
      await prefs.setBool('sknk_is_student_free', _isStudentFree);
      await prefs.setString('sknk_payment_wallet', _paymentWalletNumber);

      final firestore = _firebaseService.firestore;
      if (firestore != null) {
        await firestore.collection('settings').doc('commission').set({
          'ownerPercent': _ownerCommissionPercent,
          'studentPercent': _studentCommissionPercent,
          'platformDepositAmount': _platformDepositAmount,
          'isOwnerFree': _isOwnerFree,
          'isStudentFree': _isStudentFree,
          'paymentWalletNumber': _paymentWalletNumber,
          'updatedAt': DateTime.now().toIso8601String(),
        }, SetOptions(merge: true));
      }
    } catch (e) {
      debugPrint('Error saving commissions: $e');
    }
  }
}
