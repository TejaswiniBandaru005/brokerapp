import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:intl/intl.dart';

import '../../providers/auth_provider.dart';
import '../../providers/wallet_provider.dart'; // ✅ must exist
import '../../config/theme_config.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  @override
  void initState() {
    super.initState();
    _loadWalletData();
  }

  Future<void> _loadWalletData() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final walletProvider = Provider.of<WalletProvider>(context, listen: false);

    if (authProvider.currentBroker != null) {
      await walletProvider.loadWallet(authProvider.currentBroker!.id);
      await walletProvider.loadTransactions(authProvider.currentBroker!.id);
    }
  }

  void _showWithdrawDialog() {
    final amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Withdraw Funds'),
        content: TextField(
          controller: amountController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Amount (₹)',
            prefixText: '₹ ',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final amount = double.tryParse(amountController.text);
              if (amount != null && amount > 0) {
                final authProvider =
                Provider.of<AuthProvider>(context, listen: false);
                final walletProvider =
                Provider.of<WalletProvider>(context, listen: false);

                final success = await walletProvider.withdrawFunds(
                  brokerId: authProvider.currentBroker!.id,
                  amount: amount,
                );

                if (mounted) {
                  Navigator.pop(context);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          success
                              ? 'Withdrawal successful'
                              : walletProvider.errorMessage ?? 'Withdrawal failed',
                        ),
                        backgroundColor:
                            success ? ThemeConfig.successColor : ThemeConfig.errorColor,
                      ),
                    );
                  }
                }
              }
            },
            child: const Text('Withdraw'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Wallet',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: ThemeConfig.textPrimaryColor,
          ),
        ),
      ),
      body: Consumer<WalletProvider>(
        builder: (context, walletProvider, _) {
          // ✅ Check for loading and null wallet
          final wallet = walletProvider.wallet;
          final transactions = walletProvider.transactions;

          if (walletProvider.isLoading && wallet == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return RefreshIndicator(
            onRefresh: _loadWalletData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Wallet card
                  FadeInDown(
                    duration: const Duration(milliseconds: 600),
                    child: Container(
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: ThemeConfig.elevatedShadow,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Available Balance',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                              Icon(
                                Icons.account_balance_wallet,
                                color: Colors.white.withValues(alpha: 0.5),
                                size: 32,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '₹${wallet?.balance.toStringAsFixed(2) ?? "0.00"}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Divider(color: Colors.white24),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Total Earned',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '₹${wallet?.totalEarned.toStringAsFixed(2) ?? "0.00"}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              ElevatedButton.icon(
                                onPressed: (wallet?.balance ?? 0) > 0
                                    ? _showWithdrawDialog
                                    : null,
                                icon: const Icon(Icons.account_balance, size: 18),
                                label: const Text('Withdraw'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: ThemeConfig.primaryColor,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Transactions header
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: FadeInUp(
                      duration: const Duration(milliseconds: 600),
                      delay: const Duration(milliseconds: 200),
                      child: const Text(
                        'Recent Transactions',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: ThemeConfig.textPrimaryColor,
                        ),
                      ),
                    ),
                  ),

                  // Transactions list
                  if (transactions.isEmpty)
                    FadeIn(
                      child: Padding(
                        padding: const EdgeInsets.all(48),
                        child: Column(
                          children: [
                            Icon(
                              Icons.receipt_long_outlined,
                              size: 80,
                              color: Colors.grey[300],
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'No transactions yet',
                              style: TextStyle(
                                color: ThemeConfig.textSecondaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: transactions.length,
                      itemBuilder: (context, index) {
                        final transaction = transactions[index];
                        final isCredit =
                            transaction.transactionType.toLowerCase() == "credit";

                        return FadeInUp(
                          duration: Duration(milliseconds: 300 + (index * 100)),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: isCredit
                                  ? ThemeConfig.successColor.withValues(alpha: 0.1)
                                  : ThemeConfig.errorColor.withValues(alpha: 0.1),
                              child: Icon(
                                isCredit
                                    ? Icons.arrow_downward
                                    : Icons.arrow_upward,
                                color: isCredit
                                    ? ThemeConfig.successColor
                                    : ThemeConfig.errorColor,
                              ),
                            ),
                            title: Text(
                              transaction.description,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              transaction.createdAt != null
                                  ? DateFormat('MMM dd, yyyy • hh:mm a')
                                  .format(transaction.createdAt!)
                                  : 'Unknown date',
                              style: const TextStyle(fontSize: 12),
                            ),
                            trailing: Text(
                              '${isCredit ? "+" : "-"}₹${transaction.amount.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isCredit
                                    ? ThemeConfig.successColor
                                    : ThemeConfig.errorColor,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
