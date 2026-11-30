import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';

class LegalPagesScreen extends StatelessWidget {
  const LegalPagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Terms & Policies', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: const [
            AppCard(
              margin: EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('CountryDrive Rental Agreement', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.darkNavy)),
                  SizedBox(height: 8),
                  Text(
                    '1. Permitted Drivers: Only the registered customer who has submitted verified KYC documents is permitted to drive the rented vehicle.\n'
                    '2. Commercial Split: Host receives 80% Net of completed bookings, and CountryDrive retains 20% platform & maintenance commission.\n'
                    '3. Security Deposit: Fully refundable upon return handover within 3 business days.\n'
                    '4. Traffic Challans: The customer is solely liable for all traffic violations and Fastag tolls accrued during the rental window.',
                    style: TextStyle(fontSize: 12, height: 1.5, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Privacy Policy & Data Security', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.darkNavy)),
                  SizedBox(height: 8),
                  Text(
                    'Your personal information, Aadhaar numbers, and driving licence images are securely encrypted and transmitted via TLS 1.3 to comply with India Digital Personal Data Protection (DPDP) Act. Location data is collected solely during active trips for roadside safety and fleet tracking.',
                    style: TextStyle(fontSize: 12, height: 1.5, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
