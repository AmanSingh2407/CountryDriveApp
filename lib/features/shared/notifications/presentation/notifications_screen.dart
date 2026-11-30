import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifications = [
      {
        'title': 'Trip Confirmed!',
        'body': 'Your Hyundai Creta booking #CD-2024-9841 is confirmed. Hub pickup is ready.',
        'time': '10 mins ago',
        'isRead': false,
      },
      {
        'title': 'Deposit Released',
        'body': 'Refund of ₹2,000 for trip #CD-2024-8501 has been credited to your wallet.',
        'time': '2 hours ago',
        'isRead': true,
      },
      {
        'title': 'Weekend Road Trip Discount',
        'body': 'Use code COUNTRYFIRST to save ₹500 on all SUV bookings this weekend.',
        'time': 'Yesterday',
        'isRead': true,
      },
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Notifications', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          final n = notifications[index];
          final isRead = n['isRead'] as bool;

          return AppCard(
            margin: const EdgeInsets.only(bottom: 12),
            backgroundColor: isRead ? Colors.white : AppColors.softOrange.withValues(alpha: 0.3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.notifications_active_rounded,
                  color: isRead ? AppColors.textSecondary : AppColors.primaryOrange,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(n['title'] as String, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.darkNavy)),
                      const SizedBox(height: 4),
                      Text(n['body'] as String, style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      const SizedBox(height: 6),
                      Text(n['time'] as String, style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
