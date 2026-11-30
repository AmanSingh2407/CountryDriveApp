import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

enum BadgeType { success, warning, error, info }

class StatusBadge extends StatelessWidget {
  final String status;
  final String? customLabel;
  final BadgeType? type;

  const StatusBadge({
    super.key,
    required this.status,
    this.customLabel,
    this.type,
  });

  @override
  Widget build(BuildContext context) {
    final normalized = status.toUpperCase().trim();
    Color bg;
    Color fg;
    IconData? icon;

    if (type != null) {
      switch (type!) {
        case BadgeType.success:
          bg = AppColors.successLight;
          fg = AppColors.successGreen;
          icon = Icons.check_circle_rounded;
          break;
        case BadgeType.warning:
          bg = AppColors.warningLight;
          fg = AppColors.warningAmber;
          icon = Icons.hourglass_top_rounded;
          break;
        case BadgeType.error:
          bg = AppColors.errorLight;
          fg = AppColors.errorRed;
          icon = Icons.cancel_rounded;
          break;
        case BadgeType.info:
          bg = AppColors.trustBlueLight;
          fg = AppColors.trustBlue;
          icon = Icons.info_rounded;
          break;
      }
    } else {
      switch (normalized) {
        case 'CONFIRMED':
        case 'APPROVED':
        case 'VERIFIED':
        case 'COMPLETED':
        case 'AVAILABLE':
        case 'PAID':
          bg = AppColors.successLight;
          fg = AppColors.successGreen;
          icon = Icons.check_circle_rounded;
          break;

        case 'ACTIVE':
        case 'ON_TRIP':
          bg = AppColors.trustBlueLight;
          fg = AppColors.trustBlue;
          icon = Icons.navigation_rounded;
          break;

        case 'PENDING':
        case 'PAYMENT_PENDING':
        case 'RETURN_PENDING':
        case 'UNDER_REVIEW':
        case 'PENDING_INSPECTION':
          bg = AppColors.warningLight;
          fg = AppColors.warningAmber;
          icon = Icons.hourglass_top_rounded;
          break;

        case 'CANCELLED':
        case 'REJECTED':
        case 'FAILED':
          bg = AppColors.errorLight;
          fg = AppColors.errorRed;
          icon = Icons.cancel_rounded;
          break;

        default:
          bg = AppColors.background;
          fg = AppColors.textSecondary;
          icon = Icons.circle;
          break;
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: fg),
          const SizedBox(width: 4),
          Text(
            customLabel ?? _formatLabel(status),
            style: TextStyle(
              color: fg,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  String _formatLabel(String raw) {
    return raw.replaceAll('_', ' ').toUpperCase();
  }
}
