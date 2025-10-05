// lib/models/transaction_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class TransactionModel {
  final String id;
  final String brokerId;
  final String description;
  final double amount;
  final String transactionType;
  final DateTime? createdAt;

  TransactionModel({
    required this.id,
    required this.brokerId,
    required this.description,
    required this.amount,
    required this.transactionType,
    this.createdAt,
  });

  bool get isCredit => transactionType.toLowerCase() == 'credit';

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    Timestamp? ts = json['created_at'] as Timestamp?;
    return TransactionModel(
      id: json['id'] as String,
      brokerId: json['broker_id'] as String,
      description: json['description'] as String? ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      transactionType: json['transaction_type'] as String? ?? 'debit',
      createdAt: ts?.toDate(),
    );
  }
}
