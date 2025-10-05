// lib/models/wallet_model.dart
class WalletModel {
  final String id;
  final String brokerId;
  final double balance;
  final double totalEarned;

  WalletModel({
    required this.id,
    required this.brokerId,
    required this.balance,
    required this.totalEarned,
  });

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    return WalletModel(
      id: json['id'] as String,
      brokerId: json['broker_id'] as String,
      balance: (json['balance'] ?? 0).toDouble(),
      totalEarned: (json['total_earned'] ?? 0).toDouble(),
    );
  }
}
