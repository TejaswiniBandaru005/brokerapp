// lib/providers/wallet_provider.dart
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/wallet_model.dart';
import '../models/transaction_model.dart';

class WalletProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  WalletModel? _wallet;
  List<TransactionModel> _transactions = [];
  bool _isLoading = false;
  String? _errorMessage;

  WalletModel? get wallet => _wallet;
  List<TransactionModel> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadWallet(String brokerId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection('broker_wallet')
          .where('broker_id', isEqualTo: brokerId)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final doc = snapshot.docs.first;
        _wallet = WalletModel.fromJson({
          'id': doc.id,
          ...doc.data(),
        });
      } else {
        final newDoc = await _firestore.collection('broker_wallet').add({
          'broker_id': brokerId,
          'balance': 0.0,
          'total_earned': 0.0,
          'created_at': FieldValue.serverTimestamp(),
        });
        _wallet = WalletModel(
          id: newDoc.id,
          brokerId: brokerId,
          balance: 0,
          totalEarned: 0,
        );
      }
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadTransactions(String brokerId) async {
    try {
      final snapshot = await _firestore
          .collection('transactions')
          .where('broker_id', isEqualTo: brokerId)
          .orderBy('created_at', descending: true)
          .get();

      _transactions = snapshot.docs
          .map((doc) => TransactionModel.fromJson({
        'id': doc.id,
        ...doc.data(),
      }))
          .toList();
    } catch (e) {
      _errorMessage = e.toString();
    }

    notifyListeners();
  }

  Future<bool> withdrawFunds({
    required String brokerId,
    required double amount,
  }) async {
    if (_wallet == null || _wallet!.balance < amount) {
      _errorMessage = 'Insufficient balance';
      notifyListeners();
      return false;
    }

    try {
      final walletQuery = await _firestore
          .collection('broker_wallet')
          .where('broker_id', isEqualTo: brokerId)
          .limit(1)
          .get();

      if (walletQuery.docs.isEmpty) return false;
      final walletDoc = walletQuery.docs.first;

      await _firestore.runTransaction((transaction) async {
        final walletRef = walletDoc.reference;
        final walletSnapshot = await transaction.get(walletRef);

        final currentBalance = (walletSnapshot['balance'] ?? 0).toDouble();
        final newBalance = currentBalance - amount;

        final txRef = _firestore.collection('transactions').doc();
        transaction.set(txRef, {
          'broker_id': brokerId,
          'amount': amount,
          'transaction_type': 'debit',
          'status': 'completed',
          'description': 'Withdrawal',
          'created_at': FieldValue.serverTimestamp(),
        });

        transaction.update(walletRef, {
          'balance': newBalance,
          'updated_at': FieldValue.serverTimestamp(),
        });
      });

      await loadWallet(brokerId);
      await loadTransactions(brokerId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
