import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/toast_service.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/status_badge.dart';

class VendorSettlementScreen extends StatefulWidget {
  const VendorSettlementScreen({super.key});

  @override
  State<VendorSettlementScreen> createState() => _VendorSettlementScreenState();
}

class _VendorSettlementScreenState extends State<VendorSettlementScreen> {
  double _pendingBalance = 12400.0;

  void _copyBankDetails() {
    Clipboard.setData(const ClipboardData(
      text: 'Bank: State Bank of India\nA/C Holder: Vikram Sharma\nA/C No: 39810298080\nIFSC: SBIN0001234',
    ));
    ToastService.showSuccess(context, 'Bank account & IFSC copied to clipboard!');
  }

  void _showWithdrawalDialog() {
    final amountController = TextEditingController(text: _pendingBalance.toInt().toString());
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Request Payout Withdrawal', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Funds will be transferred directly to your verified bank account via NEFT / IMPS within 24 hours.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                prefixText: '₹ ',
                hintText: 'Enter amount',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryOrange),
            onPressed: () {
              Navigator.pop(ctx);
              setState(() => _pendingBalance = 0.0);
              ToastService.showSuccess(context, 'Withdrawal request submitted! UTR will be issued once processed.');
            },
            child: const Text('Confirm Request', style: TextStyle(color: Colors.white)),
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
        title: const Text('Settlements & Payouts', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Available Balance Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.darkNavy,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Available for Withdrawal', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  const SizedBox(height: 6),
                  Text(
                    CurrencyFormatter.format(_pendingBalance),
                    style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    title: 'Withdraw to Bank',
                    icon: Icons.account_balance_rounded,
                    onPressed: _pendingBalance > 0 ? _showWithdrawalDialog : null,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Receiving Bank Account Card
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Receiving Bank Account', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
                TextButton.icon(
                  onPressed: _copyBankDetails,
                  icon: const Icon(Icons.copy_rounded, size: 14, color: AppColors.primaryOrange),
                  label: const Text('Copy Details', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.primaryOrange, fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 8),

            AppCard(
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.softOrange,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.account_balance_rounded, color: AppColors.primaryOrange, size: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text('State Bank of India', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.darkNavy)),
                            SizedBox(height: 2),
                            Text('A/C: SBI ••8080 (Primary)', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                      const StatusBadge(status: 'VERIFIED', type: BadgeType.success),
                    ],
                  ),
                  const Divider(height: 20),
                  _BankDetailRow(label: 'Account Holder', value: 'Vikram Sharma'),
                  _BankDetailRow(label: 'IFSC Code', value: 'SBIN0001234'),
                  _BankDetailRow(label: 'UPI ID', value: 'vikram@okaxis'),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Payout History
            const Text('Recent Bank Disbursals', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
            const SizedBox(height: 10),

            _PayoutHistoryTile(
              amount: '₹36,100.00',
              utr: 'UTR: CMS391820491823',
              date: '20 Nov 2024 • NEFT Direct Transfer',
              status: 'PAID',
            ),
            _PayoutHistoryTile(
              amount: '₹28,450.00',
              utr: 'UTR: CMS381729381720',
              date: '10 Nov 2024 • NEFT Direct Transfer',
              status: 'PAID',
            ),
          ],
        ),
      ),
    );
  }
}

class _BankDetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _BankDetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.darkNavy)),
        ],
      ),
    );
  }
}

class _PayoutHistoryTile extends StatelessWidget {
  final String amount;
  final String utr;
  final String date;
  final String status;

  const _PayoutHistoryTile({
    required this.amount,
    required this.utr,
    required this.date,
    required this.status,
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
              color: AppColors.successGreen.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_rounded, color: AppColors.successGreen, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(amount, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: AppColors.darkNavy)),
                const SizedBox(height: 2),
                Text(utr, style: TextStyle(fontSize: 11, color: AppColors.trustBlue, fontWeight: FontWeight.w600)),
                Text(date, style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
              ],
            ),
          ),
          StatusBadge(status: status, type: BadgeType.success),
        ],
      ),
    );
  }
}
