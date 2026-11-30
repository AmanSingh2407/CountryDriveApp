import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/toast_service.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/primary_button.dart';

class VendorGpsTrackerScreen extends StatelessWidget {
  final String bookingId;

  const VendorGpsTrackerScreen({super.key, required this.bookingId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Live Fleet GPS Tracker', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Map Visual Simulation Box
            Container(
              height: 260,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.primaryOrange.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.directions_car_filled_rounded, color: AppColors.primaryOrange, size: 36),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Near DND Flyway, Noida',
                          style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy, fontSize: 13),
                        ),
                        const Text(
                          'Speed: 52 km/h • Heading South',
                          style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.successGreen,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text('IGNITION ON', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900)),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Live Telemetry
            AppCard(
              child: Column(
                children: [
                  _TrackerRow(label: 'Assigned Vehicle', value: 'Hyundai Creta (DL-01-AB-1234)'),
                  const Divider(height: 12),
                  _TrackerRow(label: 'Renter Customer', value: 'Aarav Gupta'),
                  const Divider(height: 12),
                  _TrackerRow(label: 'Trip Total Distance', value: '84.6 km covered'),
                  const Divider(height: 12),
                  _TrackerRow(label: 'Geofence Region', value: 'Delhi NCR (Compliant)'),
                ],
              ),
            ),

            const SizedBox(height: 24),

            PrimaryButton(
              title: 'Remotely Sound Horn / Alert',
              icon: Icons.volume_up_rounded,
              onPressed: () {
                ToastService.showSuccess(context, 'Vehicle horn command dispatched via telemetry!');
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TrackerRow extends StatelessWidget {
  final String label;
  final String value;

  const _TrackerRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
        ],
      ),
    );
  }
}
