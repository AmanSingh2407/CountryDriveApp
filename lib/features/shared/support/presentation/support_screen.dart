import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/toast_service.dart';
import '../../../../core/widgets/app_card.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();

  void _showNewTicketDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create Support Ticket', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: _subjectController, decoration: const InputDecoration(hintText: 'Subject...')),
            const SizedBox(height: 12),
            TextField(controller: _messageController, maxLines: 3, decoration: const InputDecoration(hintText: 'Describe issue in detail...')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryOrange),
            onPressed: () {
              Navigator.pop(ctx);
              ToastService.showSuccess(context, 'Ticket created. Our support team will reply within 30 mins.');
            },
            child: const Text('Submit', style: TextStyle(color: Colors.white)),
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
        title: const Text('Help & Support', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Quick 24x7 Help Card
            AppCard(
              child: Row(
                children: [
                  const Icon(Icons.phone_in_talk_rounded, color: AppColors.primaryOrange, size: 32),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('24x7 Emergency Helpline', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
                        Text('Toll-free: 1800-COUNTRY (2686879)', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Active Tickets
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('My Support Tickets', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
                TextButton(
                  onPressed: _showNewTicketDialog,
                  child: const Text('+ New Ticket', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.primaryOrange)),
                ),
              ],
            ),
            AppCard(
              child: Column(
                children: const [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Fastag deduction query for trip CD-2024-8501', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                    subtitle: Text('Ticket #TK-9812 • Resolved yesterday'),
                    trailing: Icon(Icons.check_circle_rounded, color: AppColors.successGreen, size: 20),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // FAQs
            const Text('Frequently Asked Questions', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
            const SizedBox(height: 8),
            const ExpansionTile(
              title: Text('How is the security deposit refunded?', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              children: [
                Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'Once the return inspection is completed without un-reported damage, the security deposit is instantly credited back to your CountryDrive wallet or returned to your source account within 3 business days.',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
            const ExpansionTile(
              title: Text('What documents are required at pickup?', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              children: [
                Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'Your original valid driving licence and original Aadhaar card must be presented for physical matching at the hub.',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
