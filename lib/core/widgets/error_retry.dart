import 'package:flutter/material.dart';
import 'package:country_drive/core/theme/app_colors.dart';
import 'package:country_drive/core/widgets/primary_button.dart';

class ErrorRetry extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback onRetry;
  final bool isOffline;

  const ErrorRetry({
    super.key,
    this.title = 'Something went wrong',
    required this.message,
    required this.onRetry,
    this.isOffline = false,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isOffline ? AppColors.trustBlueLight : AppColors.errorLight,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isOffline ? Icons.wifi_off_rounded : Icons.error_outline_rounded,
                size: 44,
                color: isOffline ? AppColors.trustBlue : AppColors.errorRed,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isOffline ? 'No Internet Connection' : title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.darkNavy,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              text: 'Try Again',
              onPressed: onRetry,
              icon: Icons.refresh_rounded,
              width: 160,
              height: 44,
            ),
          ],
        ),
      ),
    );
  }
}
