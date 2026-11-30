import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/toast_service.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../domain/booking_models.dart';

class LiveTripScreen extends StatelessWidget {
  final BookingModel booking;

  const LiveTripScreen({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Live Trip Status', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
        actions: [
          IconButton(
            icon: const Icon(Icons.sos_rounded, color: AppColors.errorRed, size: 28),
            onPressed: () {
              ToastService.showSuccess(context, 'Emergency Roadside Assistance contacted (24x7: 1800-COUNTRY)');
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Live Status Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.darkNavy,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.trip_origin_rounded, color: AppColors.successGreen, size: 16),
                          SizedBox(width: 6),
                          Text('TRIP IN PROGRESS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
                        ],
                      ),
                      Text(booking.bookingNumber, style: const TextStyle(color: Colors.white70, fontSize: 11)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    booking.vehicle?.displayName ?? 'Active Vehicle',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Return by: ${DateFormatter.formatDateTime(booking.endDate)}',
                    style: const TextStyle(color: AppColors.primaryOrange, fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Live Telemetry / GPS Card
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.gps_fixed_rounded, color: AppColors.primaryOrange, size: 18),
                      SizedBox(width: 8),
                      Text('GPS & Telemetry', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _TelemetryItem(title: 'Speed', value: '45 km/h', icon: Icons.speed_rounded),
                      _TelemetryItem(title: 'Odometer', value: '14,312 km', icon: Icons.alt_route_rounded),
                      _TelemetryItem(title: 'Fuel / SOC', value: '78%', icon: Icons.local_gas_station_rounded),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Hub Return Card
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Scheduled Drop-off Location', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
                  const SizedBox(height: 6),
                  Text(booking.pickupAddress, style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  const SizedBox(height: 12),
                  SecondaryButton(
                    title: 'Open in Google Maps',
                    icon: Icons.map_rounded,
                    onPressed: () {
                      ToastService.showSuccess(context, 'Opening turn-by-turn navigation in Maps...');
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Return Action Button
            PrimaryButton(
              title: 'Start Return Inspection',
              icon: Icons.camera_alt_rounded,
              onPressed: () {
                context.push('/user/inspection/${booking.id}', extra: {'booking': booking, 'type': 'RETURN'});
              },
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.borderLight),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                ToastService.showSuccess(context, 'Host Vikram Sharma: +91 98765 43211');
              },
              child: const Text('Call Host Partner', style: TextStyle(color: AppColors.darkNavy, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }
}

class _TelemetryItem extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _TelemetryItem({required this.title, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primaryOrange, size: 22),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.darkNavy)),
        Text(title, style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
      ],
    );
  }
}
