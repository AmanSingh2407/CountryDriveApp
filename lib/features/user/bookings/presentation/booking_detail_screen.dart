import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/toast_service.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../../../../core/widgets/status_badge.dart';
import '../domain/booking_models.dart';
import 'booking_providers.dart';

class BookingDetailScreen extends ConsumerStatefulWidget {
  final String bookingId;
  final BookingModel? initialBooking;

  const BookingDetailScreen({
    super.key,
    required this.bookingId,
    this.initialBooking,
  });

  @override
  ConsumerState<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends ConsumerState<BookingDetailScreen> {
  void _showCancelDialog(BookingModel booking) {
    final reasonController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Booking?', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Cancellation fee may apply as per the cancellation policy. An estimated refund of 90% will be processed to your source account within 3-5 business days.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                hintText: 'Reason for cancellation...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Keep Booking'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.errorRed),
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(bookingRepositoryProvider).cancelBooking(
                booking.id,
                reasonController.text.trim().isEmpty ? 'Customer requested' : reasonController.text.trim(),
              );
              ref.invalidate(myBookingsProvider);
              if (mounted) {
                ToastService.showSuccess(context, 'Booking cancelled. Refund initiated.');
                context.pop();
              }
            },
            child: const Text('Confirm Cancel', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showExtensionDialog(BookingModel booking) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Extend Rental', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Add extra hours or days to your current active trip. Extension request will be sent to the host for approval.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.more_time_rounded, color: AppColors.primaryOrange),
              title: const Text('+ 4 Hours Extension', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              subtitle: const Text('Estimated fare: ₹600 + GST'),
              trailing: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryOrange),
                onPressed: () async {
                  Navigator.pop(ctx);
                  await ref.read(bookingRepositoryProvider).requestExtension(
                    booking.id,
                    booking.endDate.add(const Duration(hours: 4)),
                  );
                  if (mounted) {
                    ToastService.showSuccess(context, 'Extension request sent to host!');
                  }
                },
                child: const Text('Request', style: TextStyle(color: Colors.white, fontSize: 11)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDisputeDialog(BookingModel booking) {
    final disputeController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Raise a Dispute / Issue', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Need assistance with security deposit, vehicle condition or host communication?', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 12),
            TextField(
              controller: disputeController,
              maxLines: 3,
              decoration: const InputDecoration(hintText: 'Describe your dispute...', border: OutlineInputBorder()),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.darkNavy),
            onPressed: () {
              Navigator.pop(ctx);
              ToastService.showSuccess(context, 'Dispute ticket raised. CountryDrive support will contact you.');
            },
            child: const Text('Submit Dispute', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookingAsync = ref.watch(bookingDetailProvider(widget.bookingId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Booking Details', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
        actions: [
          IconButton(
            icon: const Icon(Icons.headset_mic_outlined, color: AppColors.darkNavy),
            onPressed: () {
              final b = bookingAsync.value ?? widget.initialBooking;
              if (b != null) _showDisputeDialog(b);
            },
          ),
        ],
      ),
      body: bookingAsync.when(
        data: (booking) => _buildBookingBody(context, booking),
        loading: () => widget.initialBooking != null
            ? _buildBookingBody(context, widget.initialBooking!)
            : const Center(child: CircularProgressIndicator(color: AppColors.primaryOrange)),
        error: (e, _) => widget.initialBooking != null
            ? _buildBookingBody(context, widget.initialBooking!)
            : Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildBookingBody(BuildContext context, BookingModel booking) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Status Header Card
          AppCard(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(booking.bookingNumber, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.darkNavy)),
                    Text('Booked on ${DateFormatter.formatDate(booking.createdAt)}', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  ],
                ),
                StatusBadge(status: booking.status),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Vehicle Card
          if (booking.vehicle != null)
            AppCard(
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppColors.softOrange,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      booking.vehicle!.vehicleType == 'CAR' ? Icons.directions_car_rounded : Icons.two_wheeler_rounded,
                      color: AppColors.primaryOrange,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(booking.vehicle!.displayName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
                        Text('Reg: ${booking.vehicle!.registrationNumber}', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        Text('Host: ${booking.vehicle!.hostName}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.trustBlue)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 16),

          // Schedule & Hub Card
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Schedule & Location', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('PICKUP', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.textSecondary)),
                        Text(DateFormatter.formatDateTime(booking.startDate), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.darkNavy)),
                      ],
                    ),
                    const Icon(Icons.arrow_forward_rounded, color: AppColors.textSecondary, size: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('RETURN', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.textSecondary)),
                        Text(DateFormatter.formatDateTime(booking.endDate), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.darkNavy)),
                      ],
                    ),
                  ],
                ),
                const Divider(height: 20),
                Row(
                  children: [
                    const Icon(Icons.location_on_rounded, color: AppColors.primaryOrange, size: 18),
                    const SizedBox(width: 8),
                    Expanded(child: Text(booking.pickupAddress, style: TextStyle(fontSize: 12, color: AppColors.textSecondary))),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Payment Summary Card
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Payment Summary', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total Paid', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    Text(CurrencyFormatter.format(booking.totalAmount), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: AppColors.darkNavy)),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Security Deposit (Refundable)', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    Text(CurrencyFormatter.format(booking.securityDeposit), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.successGreen)),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Action Buttons depending on status
          if (booking.status == 'CONFIRMED' || booking.status == 'PENDING') ...[
            PrimaryButton(
              title: 'Start Pickup Inspection',
              icon: Icons.camera_alt_rounded,
              onPressed: () {
                context.push('/user/inspection/${booking.id}', extra: {'booking': booking, 'type': 'PICKUP'});
              },
            ),
            const SizedBox(height: 10),
            SecondaryButton(
              title: 'Cancel Booking',
              onPressed: () => _showCancelDialog(booking),
            ),
          ] else if (booking.status == 'ACTIVE') ...[
            PrimaryButton(
              title: 'Live Trip & Navigation',
              icon: Icons.navigation_rounded,
              onPressed: () {
                context.push('/user/rental/${booking.id}', extra: {'booking': booking});
              },
            ),
            const SizedBox(height: 10),
            SecondaryButton(
              title: 'Request Trip Extension',
              onPressed: () => _showExtensionDialog(booking),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.primaryOrange),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                context.push('/user/inspection/${booking.id}', extra: {'booking': booking, 'type': 'RETURN'});
              },
              child: const Text('Complete Return Handover', style: TextStyle(color: AppColors.primaryOrange, fontWeight: FontWeight.w800)),
            ),
          ] else if (booking.status == 'COMPLETED') ...[
            PrimaryButton(
              title: 'Rate & Review Rental',
              icon: Icons.star_outline_rounded,
              onPressed: () {
                ToastService.showSuccess(context, 'Thank you! Review submitted.');
              },
            ),
          ],
        ],
      ),
    );
  }
}
