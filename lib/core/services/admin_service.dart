import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';
import 'firebase_service.dart';

class AdminStatistics {
  final int totalStudents;
  final int totalOwners;
  final int totalProperties;
  final int activeProperties;
  final int totalViewings;
  final int totalContracts;
  final double totalFinancialVolume;
  final double totalCommissionsCollected;
  final double totalCommissionsPending;
  final Map<String, int> universityDistribution;
  final Map<String, int> housingTypeDistribution;

  int get pendingViewings => totalViewings;
  double get pendingEscrowTotal => totalCommissionsPending;

  AdminStatistics({
    required this.totalStudents,
    required this.totalOwners,
    required this.totalProperties,
    required this.activeProperties,
    required this.totalViewings,
    required this.totalContracts,
    required this.totalFinancialVolume,
    required this.totalCommissionsCollected,
    required this.totalCommissionsPending,
    this.universityDistribution = const {},
    this.housingTypeDistribution = const {},
  });
}

class FinancialRecord {
  final String id;
  final String title;
  final String partyName;
  final String partyRole; // 'طالب' or 'مالك'
  final String partyPhone;
  final String propertyTitle;
  final double totalAmount;
  final double commissionAmount;
  final String status; // 'محصلة' or 'معلقة'
  final DateTime date;

  FinancialRecord({
    required this.id,
    required this.title,
    required this.partyName,
    required this.partyRole,
    required this.partyPhone,
    required this.propertyTitle,
    required this.totalAmount,
    required this.commissionAmount,
    required this.status,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'partyName': partyName,
      'partyRole': partyRole,
      'partyPhone': partyPhone,
      'propertyTitle': propertyTitle,
      'totalAmount': totalAmount,
      'commissionAmount': commissionAmount,
      'status': status,
      'date': date.toIso8601String(),
    };
  }

  factory FinancialRecord.fromMap(Map<String, dynamic> map, String id) {
    return FinancialRecord(
      id: id,
      title: map['title'] ?? 'معاملة مالية',
      partyName: map['partyName'] ?? 'مستخدم',
      partyRole: map['partyRole'] ?? 'طالب',
      partyPhone: map['partyPhone'] ?? '',
      propertyTitle: map['propertyTitle'] ?? '',
      totalAmount: (map['totalAmount'] as num?)?.toDouble() ?? 0.0,
      commissionAmount: (map['commissionAmount'] as num?)?.toDouble() ?? 0.0,
      status: map['status'] ?? 'محصلة',
      date: map['date'] != null
          ? DateTime.tryParse(map['date']) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

class AdminAccount {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String role; // 'مدير عام' or 'إدارة مستخدمين' or 'حسابات ومالية'
  final DateTime createdAt;
  final bool isSuperAdmin;

  AdminAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.createdAt,
    this.isSuperAdmin = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'createdAt': createdAt.toIso8601String(),
      'isSuperAdmin': isSuperAdmin,
    };
  }

  factory AdminAccount.fromMap(Map<String, dynamic> map, String id) {
    final email = map['email'] ?? '';
    final isSuper =
        email.toString().toLowerCase().trim() == UserModel.superAdminEmail;
    return AdminAccount(
      id: id,
      name: map['name'] ?? 'مسؤول سكنك',
      email: email,
      phone: map['phone'] ?? '',
      role: isSuper
          ? 'مدير عام النظام (Super Admin)'
          : (map['role'] ?? 'مشرف نظام'),
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt']) ?? DateTime.now()
          : DateTime.now(),
      isSuperAdmin: isSuper,
    );
  }
}

class AdminService {
  final FirebaseService _firebaseService = FirebaseService();

  FirebaseFirestore? get _firestore =>
      _firebaseService.firestore ??
      (_firebaseService.isInitialized ? FirebaseFirestore.instance : null);

  // 1. Fetch Real-time Statistics
  Future<AdminStatistics> fetchStatistics() async {
    int studentsCount = 0;
    int ownersCount = 0;
    int propertiesCount = 0;
    int activeProps = 0;
    int viewingsCount = 0;
    int contractsCount = 0;
    double volume = 0.0;
    double commissionsCollected = 0.0;
    double commissionsPending = 0.0;

    final Map<String, int> uniDist = {};
    final Map<String, int> typeDist = {};

    try {
      final firestore = _firestore;
      if (firestore != null) {
        // Users collection
        final usersSnap = await firestore.collection('users').get();
        for (final doc in usersSnap.docs) {
          final data = doc.data();
          final r = data['role']?.toString();
          if (r == 'student') studentsCount++;
          if (r == 'owner') ownersCount++;
        }

        // Properties collection
        final propsSnap = await firestore.collection('properties').get();
        propertiesCount = propsSnap.docs.length;
        for (final doc in propsSnap.docs) {
          final data = doc.data();
          if (data['status'] == 'active') activeProps++;
          final uni = data['nearestUniversity']?.toString().trim();
          if (uni != null && uni.isNotEmpty) {
            uniDist[uni] = (uniDist[uni] ?? 0) + 1;
          }
          final type = data['housingType']?.toString().trim();
          if (type != null && type.isNotEmpty) {
            typeDist[type] = (typeDist[type] ?? 0) + 1;
          }
        }

        // Viewings collection
        final viewingsSnap = await firestore.collection('viewings').get();
        viewingsCount = viewingsSnap.docs.length;

        // Contracts collection
        final contractsSnap = await firestore.collection('contracts').get();
        contractsCount = contractsSnap.docs.length;

        // Transactions collection
        final transSnap = await firestore.collection('transactions').get();
        for (final doc in transSnap.docs) {
          final data = doc.data();
          final tAmount = (data['totalAmount'] as num?)?.toDouble() ?? 0.0;
          final cAmount = (data['commissionAmount'] as num?)?.toDouble() ?? 0.0;
          final status = data['status']?.toString() ?? 'محصلة';

          volume += tAmount;
          if (status == 'محصلة') {
            commissionsCollected += cAmount;
          } else {
            commissionsPending += cAmount;
          }
        }
      }
    } catch (e) {
      debugPrint('Error fetching admin statistics: $e');
    }

    return AdminStatistics(
      totalStudents: studentsCount,
      totalOwners: ownersCount,
      totalProperties: propertiesCount,
      activeProperties: activeProps,
      totalViewings: viewingsCount,
      totalContracts: contractsCount,
      totalFinancialVolume: volume,
      totalCommissionsCollected: commissionsCollected,
      totalCommissionsPending: commissionsPending,
      universityDistribution: uniDist,
      housingTypeDistribution: typeDist,
    );
  }

  // 2. Fetch Students List
  Future<List<UserModel>> fetchStudents() async {
    final List<UserModel> list = [];
    final Set<String> seenUids = {};

    try {
      final firestore = _firestore;
      if (firestore != null) {
        final snap = await firestore.collection('users').get();
        for (final doc in snap.docs) {
          final data = doc.data();
          final role = data['role']?.toString();
          if (role == 'student') {
            list.add(UserModel.fromMap(data, doc.id));
            seenUids.add(doc.id);
          }
        }
      }
    } catch (e) {
      debugPrint('Error fetching students from Firestore: $e');
    }

    // Merge any locally cached student profiles not yet in Firestore list
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final key in prefs.getKeys()) {
        if (key.startsWith('sknk_user_profile_')) {
          final raw = prefs.getString(key);
          if (raw != null) {
            final map = jsonDecode(raw) as Map<String, dynamic>;
            final user = UserModel.fromMap(map, map['uid'] ?? '');
            if (user.uid.isNotEmpty &&
                user.role == 'student' &&
                !seenUids.contains(user.uid)) {
              list.add(user);
              seenUids.add(user.uid);
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Error reading local cached students: $e');
    }

    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  // 3. Fetch Owners List
  Future<List<UserModel>> fetchOwners() async {
    final List<UserModel> list = [];
    final Set<String> seenUids = {};

    try {
      final firestore = _firestore;
      if (firestore != null) {
        final snap = await firestore.collection('users').get();
        for (final doc in snap.docs) {
          final data = doc.data();
          final role = data['role']?.toString();
          if (role == 'owner') {
            list.add(UserModel.fromMap(data, doc.id));
            seenUids.add(doc.id);
          }
        }
      }
    } catch (e) {
      debugPrint('Error fetching owners from Firestore: $e');
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      for (final key in prefs.getKeys()) {
        if (key.startsWith('sknk_user_profile_')) {
          final raw = prefs.getString(key);
          if (raw != null) {
            final map = jsonDecode(raw) as Map<String, dynamic>;
            final user = UserModel.fromMap(map, map['uid'] ?? '');
            if (user.uid.isNotEmpty &&
                user.role == 'owner' &&
                !seenUids.contains(user.uid)) {
              list.add(user);
              seenUids.add(user.uid);
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Error reading local cached owners: $e');
    }

    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  // 4. Toggle Owner Verification
  Future<bool> toggleOwnerVerification(String uid, bool currentStatus) async {
    try {
      final firestore = _firestore;
      final newStatus = !currentStatus;
      if (firestore != null) {
        await firestore.collection('users').doc(uid).update({
          'isVerified': newStatus,
        });
      }
      return newStatus;
    } catch (e) {
      debugPrint('Error toggling owner verification: $e');
      return !currentStatus;
    }
  }

  // 5. Delete User
  Future<bool> deleteUser(String uid) async {
    try {
      final firestore = _firestore;
      if (firestore != null) {
        await firestore.collection('users').doc(uid).delete();
      }
      return true;
    } catch (e) {
      debugPrint('Error deleting user: $e');
      return false;
    }
  }

  // 6. Fetch Financial & Accounting Records
  Future<List<FinancialRecord>> fetchFinancialRecords() async {
    final List<FinancialRecord> list = [];
    try {
      final firestore = _firestore;
      if (firestore != null) {
        final snap = await firestore
            .collection('transactions')
            .orderBy('date', descending: true)
            .get();
        for (final doc in snap.docs) {
          list.add(FinancialRecord.fromMap(doc.data(), doc.id));
        }
      }
    } catch (e) {
      debugPrint('Error fetching transactions: $e');
    }
    return list;
  }

  // 7. Add Financial Record
  Future<void> addFinancialRecord(FinancialRecord record) async {
    try {
      final firestore = _firestore;
      if (firestore != null) {
        await firestore
            .collection('transactions')
            .doc(record.id)
            .set(record.toMap());
      }
    } catch (e) {
      debugPrint('Error adding financial record: $e');
    }
  }

  // 8. Fetch Admins List
  Future<List<AdminAccount>> fetchAdmins() async {
    final List<AdminAccount> list = [];
    try {
      final firestore = _firestore;
      if (firestore != null) {
        final snap = await firestore.collection('admins').get();
        for (final doc in snap.docs) {
          list.add(AdminAccount.fromMap(doc.data(), doc.id));
        }
      }
    } catch (e) {
      debugPrint('Error fetching admins: $e');
    }

    // Ensure super admin noornady00@gmail.com is ALWAYS at the top
    final hasSuper = list.any(
      (a) => a.email.toLowerCase().trim() == UserModel.superAdminEmail,
    );
    if (!hasSuper) {
      list.insert(
        0,
        AdminAccount(
          id: 'super_admin_noor',
          name: 'نور نادي (المدير العام)',
          email: UserModel.superAdminEmail,
          phone: '01098765432',
          role: 'المدير العام للنظام (Super Admin)',
          createdAt: DateTime(2026, 1, 1),
          isSuperAdmin: true,
        ),
      );
    }

    return list;
  }

  // 9. Add New Admin
  Future<bool> addAdmin({
    required String name,
    required String email,
    required String phone,
    required String role,
  }) async {
    try {
      final firestore = _firestore;
      final cleanEmail = email.toLowerCase().trim();
      // Use normalized email as doc ID so Firestore rules and AuthService can
      // verify pre-authorized admins via O(1) document lookup.
      final id = cleanEmail;

      final adminAcc = AdminAccount(
        id: id,
        name: name.trim(),
        email: cleanEmail,
        phone: phone.trim(),
        role: role,
        createdAt: DateTime.now(),
        isSuperAdmin: cleanEmail == UserModel.superAdminEmail,
      );

      if (firestore != null) {
        await firestore.collection('admins').doc(id).set(adminAcc.toMap());

        // Also update or record in users collection if exists
        final userQuery = await firestore
            .collection('users')
            .where('email', isEqualTo: cleanEmail)
            .get();
        for (final doc in userQuery.docs) {
          await doc.reference.update({
            'role': 'admin',
            'profileCompleted': true,
          });
        }
      }
      return true;
    } catch (e) {
      debugPrint('Error adding admin: $e');
      return false;
    }
  }

  // 10. Remove Admin (Protected: Cannot remove super admin)
  Future<bool> removeAdmin(String adminId, String email) async {
    final cleanEmail = email.toLowerCase().trim();
    if (cleanEmail == UserModel.superAdminEmail) {
      return false; // Cannot delete super admin
    }
    try {
      final firestore = _firestore;
      if (firestore != null) {
        await firestore.collection('admins').doc(adminId).delete();
        if (cleanEmail.isNotEmpty && cleanEmail != adminId) {
          await firestore.collection('admins').doc(cleanEmail).delete();
        }
        final userQuery = await firestore
            .collection('users')
            .where('email', isEqualTo: cleanEmail)
            .get();
        for (final doc in userQuery.docs) {
          await doc.reference.update({'role': 'student'});
        }
      }
      return true;
    } catch (e) {
      debugPrint('Error removing admin: $e');
      return false;
    }
  }
}
