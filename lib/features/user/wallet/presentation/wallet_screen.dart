import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/toast_service.dart';
import '../../../../core/widgets/app_card.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  double _balance = 2450.0;

  void _showAddMoneyDialog() {
    final amountController = TextEditingController(text: '1000');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Money to Wallet', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                prefixText: '₹ ',
                hintText: 'Enter amount',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [500, 1000, 2000].map((amt) {
                return OutlinedButton(
                  onPressed: () => amountController.text = amt.toString(),
                  child: Text('+ ₹$amt', style: const TextStyle(fontSize: 11)),
                );
              }).toList(),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryOrange),
            onPressed: () {
              final added = double.tryParse(amountController.text) ?? 0;
              Navigator.pop(ctx);
              if (added > 0) {
                setState(() => _balance += added);
                ToastService.showSuccess(context, '₹$added added to your CountryDrive wallet!');
              }
            },
            child: const Text('Add Money', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('CountryDrive Wallet', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Balance Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.darkNavy, Color(0xFF1E3A5F)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total Balance', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  const SizedBox(height: 6),
                  Text(
                    CurrencyFormatter.format(_balance),
                    style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryOrange,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: _showAddMoneyDialog,
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add Money', style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text('Recent Transactions', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
            const SizedBox(height: 12),

            _TransactionTile(
              title: 'Security Deposit Refund (Creta)',
              subtitle: '22 Nov 2024 • Booking #CD-2024-8501',
              amount: '+ ₹3,000.00',
              isCredit: true,
            ),
            _TransactionTile(
              title: 'Trip Payment (Tata Nexon EV)',
              subtitle: '19 Nov 2024 • Booking #CD-2024-9912',
              amount: '- ₹2,600.00',
              isCredit: false,
            ),
            _TransactionTile(
              title: 'Added Money to Wallet',
              subtitle: '15 Nov 2024 • UPI Transfer',
              amount: '+ ₹2,000.00',
              isCredit: true,
            ),
            _TransactionTile(
              title: 'Toll & Fastag Recovery',
              subtitle: '10 Nov 2024 • Delhi-Meerut Expressway',
              amount: '- ₹160.00',
              isCredit: false,
            ),
          ],
        ),
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String amount;
  final bool isCredit;

  const _TransactionTile({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.isCredit,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isCredit ? AppColors.successGreen.withValues(alpha: 0.1) : AppColors.errorRed.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isCredit ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
              color: isCredit ? AppColors.successGreen : AppColors.errorRed,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.darkNavy)),
                const SizedBox(height: 2),
                Text(subtitle, style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Text(
            amount,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: isCredit ? AppColors.successGreen : AppColors.darkNavy,
            ),
          ),
        ],
      ),
    );
  }
}
