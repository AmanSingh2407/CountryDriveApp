import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/toast_service.dart';
import '../../../../core/widgets/app_card.dart';

class VendorReviewsScreen extends StatefulWidget {
  const VendorReviewsScreen({super.key});

  @override
  State<VendorReviewsScreen> createState() => _VendorReviewsScreenState();
}

class _VendorReviewsScreenState extends State<VendorReviewsScreen> {
  void _replyToReview(String reviewId) {
    final replyController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Respond to Review', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
        content: TextField(
          controller: replyController,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Type your official host response...', border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryOrange),
            onPressed: () {
              Navigator.pop(ctx);
              ToastService.showSuccess(context, 'Response published on vehicle listing.');
            },
            child: const Text('Post Reply', style: TextStyle(color: Colors.white)),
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
        title: const Text('Fleet Reviews & Feedback', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _ReviewCard(
            reviewer: 'Aarav Gupta',
            rating: 5,
            date: '20 Nov 2024',
            vehicle: 'Hyundai Creta (DL-01-AB-1234)',
            comment: 'Very clean car, full tank fuel and hassle free pickup handover. Vikram was very polite and helpful.',
            onReply: () => _replyToReview('r1'),
          ),
          const SizedBox(height: 12),
          _ReviewCard(
            reviewer: 'Pooja Sharma',
            rating: 5,
            date: '15 Nov 2024',
            vehicle: 'Tata Nexon EV (HR-26-DQ-5678)',
            comment: 'Superb EV driving experience. Fast-charging adapter was provided in the boot. Will book again!',
            onReply: () => _replyToReview('r2'),
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final String reviewer;
  final int rating;
  final String date;
  final String vehicle;
  final String comment;
  final VoidCallback onReply;

  const _ReviewCard({
    required this.reviewer,
    required this.rating,
    required this.date,
    required this.vehicle,
    required this.comment,
    required this.onReply,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(reviewer, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.darkNavy)),
              Row(
                children: List.generate(
                  5,
                  (index) => Icon(
                    index < rating ? Icons.star_rounded : Icons.star_border_rounded,
                    color: const Color(0xFFF59E0B),
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text('$vehicle • $date', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Text(comment, style: const TextStyle(fontSize: 12, height: 1.4, color: AppColors.darkNavy)),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onReply,
              icon: const Icon(Icons.reply_rounded, size: 16, color: AppColors.primaryOrange),
              label: const Text('Reply as Host', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.primaryOrange, fontSize: 12)),
            ),
          ),
        ],
      ),
    );
  }
}
