import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/contract_model.dart';
import 'firebase_service.dart';

class ContractService {
  final FirebaseService _firebaseService = FirebaseService();
  final List<ContractModel> _cachedContracts = [];

  List<ContractModel> get cachedContracts => _cachedContracts;

  ContractService();

  FirebaseFirestore? get _firestore =>
      _firebaseService.firestore ??
      (_firebaseService.isInitialized ? FirebaseFirestore.instance : null);

  Future<List<ContractModel>> fetchContracts({String? ownerId}) async {
    try {
      final firestore = _firestore;
      if (firestore != null) {
        Query query = firestore.collection('contracts');
        if (ownerId != null && ownerId.isNotEmpty) {
          query = query.where('ownerId', isEqualTo: ownerId);
        }
        final snapshot = await query.get();
        _cachedContracts.clear();
        for (final doc in snapshot.docs) {
          _cachedContracts.add(
            ContractModel.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          );
        }
      }
    } catch (e) {
      debugPrint('Error fetching contracts: $e');
    }
    return _cachedContracts;
  }

  Future<void> recordContract(ContractModel contract) async {
    try {
      final firestore = _firestore;
      if (firestore != null) {
        await firestore.collection('contracts').doc(contract.id).set(contract.toMap());
      }
      _cachedContracts.insert(0, contract);
    } catch (e) {
      debugPrint('Error recording contract: $e');
      _cachedContracts.insert(0, contract);
    }
  }

  Future<void> submitCommissionReceipt(String contractId, String receiptDetails) async {
    try {
      final firestore = _firestore;
      if (firestore != null) {
        await firestore.collection('contracts').doc(contractId).update({
          'commissionStatus': 'under_review',
          'receiptImage': receiptDetails,
        });
      }
    } catch (e) {
      debugPrint('Error updating commission receipt: $e');
    }

    final index = _cachedContracts.indexWhere((c) => c.id == contractId);
    if (index != -1) {
      _cachedContracts[index] = _cachedContracts[index].copyWith(
        commissionStatus: 'under_review',
        receiptImage: receiptDetails,
      );
    }
  }

  List<ContractModel> getContractsForOwner(String ownerId) {
    if (ownerId.isEmpty) return _cachedContracts;
    return _cachedContracts.where((c) => c.ownerId == ownerId).toList();
  }
}

