import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class ToastService {
  static final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static void showSuccess(dynamic messageOrContext, [String? message]) {
    final text = message ?? (messageOrContext is String ? messageOrContext : '');
    _showSnackBar(
      message: text,
      backgroundColor: AppColors.successGreen,
      icon: Icons.check_circle_rounded,
    );
  }

  static void showError(dynamic messageOrContext, [String? message]) {
    final text = message ?? (messageOrContext is String ? messageOrContext : '');
    _showSnackBar(
      message: text,
      backgroundColor: AppColors.errorRed,
      icon: Icons.error_outline_rounded,
    );
  }

  static void showInfo(dynamic messageOrContext, [String? message]) {
    final text = message ?? (messageOrContext is String ? messageOrContext : '');
    _showSnackBar(
      message: text,
      backgroundColor: AppColors.darkNavy,
      icon: Icons.info_outline_rounded,
    );
  }

  static void _showSnackBar({
    required String message,
    required Color backgroundColor,
    required IconData icon,
  }) {
    messengerKey.currentState?.hideCurrentSnackBar();
    messengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
