import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/toast_service.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/status_badge.dart';

class VendorBookingsScreen extends ConsumerStatefulWidget {
  const VendorBookingsScreen({super.key});

  @override
  ConsumerState<VendorBookingsScreen> createState() => _VendorBookingsScreenState();
}

class _VendorBookingsScreenState extends ConsumerState<VendorBookingsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _approveExtension(String bookingNumber) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Approve Extension?', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
        content: Text('Customer has requested a 4-hour extension on booking $bookingNumber with additional net earning of ₹480 (80%).'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Decline')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryOrange),
            onPressed: () {
              Navigator.pop(ctx);
              ToastService.showSuccess(context, 'Trip extension approved! Schedule updated.');
            },
            child: const Text('Approve (+₹480)', style: TextStyle(color: Colors.white)),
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
        title: const Text('Fleet Rental Bookings', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primaryOrange,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primaryOrange,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
          tabs: const [
            Tab(text: 'Active'),
            Tab(text: 'Upcoming'),
            Tab(text: 'Completed'),
            Tab(text: 'Cancelled'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Active
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _HostBookingCard(
                bookingId: 'b101',
                bookingNumber: 'CD-2024-9841',
                vehicle: 'Hyundai Creta (DL-01-AB-1234)',
                renter: 'Aarav Gupta (Masked: +91 ••••••3210)',
                schedule: 'Active Trip • Ends Today, 08:00 PM',
                netEarning: 1920.0,
                status: 'ACTIVE',
                onInspect: () {
                  context.push('/vendor/inspection/b101', extra: {'type': 'RETURN'});
                },
                onTrackGps: () {
                  context.push('/vendor/tracker/b101');
                },
                onApproveExtension: () {
                  _approveExtension('CD-2024-9841');
                },
              ),
            ],
          ),

          // Upcoming
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _HostBookingCard(
                bookingId: 'b102',
                bookingNumber: 'CD-2024-9912',
                vehicle: 'Tata Nexon EV (HR-26-DQ-5678)',
                renter: 'Priya Sharma (Masked: +91 ••••••9811)',
                schedule: 'Starts in 2 Days • 10:00 AM',
                netEarning: 4160.0,
                status: 'CONFIRMED',
                onInspect: () {
                  context.push('/vendor/inspection/b102', extra: {'type': 'PICKUP'});
                },
              ),
            ],
          ),

          // Completed
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _HostBookingCard(
                bookingId: 'b103',
                bookingNumber: 'CD-2024-8501',
                vehicle: 'Maruti Suzuki Swift (UP-16-CD-9988)',
                renter: 'Kunal Mehra (Masked: +91 ••••••4412)',
                schedule: 'Completed on 22 Nov 2024',
                netEarning: 2400.0,
                status: 'COMPLETED',
              ),
            ],
          ),

          // Cancelled
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _HostBookingCard(
                bookingId: 'b104',
                bookingNumber: 'CD-2024-7120',
                vehicle: 'Royal Enfield Classic 350',
                renter: 'Rohit Roy',
                schedule: 'Cancelled before pickup',
                netEarning: 0.0,
                status: 'CANCELLED',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HostBookingCard extends StatelessWidget {
  final String bookingId;
  final String bookingNumber;
  final String vehicle;
  final String renter;
  final String schedule;
  final double netEarning;
  final String status;
  final VoidCallback? onInspect;
  final VoidCallback? onTrackGps;
  final VoidCallback? onApproveExtension;

  const _HostBookingCard({
    required this.bookingId,
    required this.bookingNumber,
    required this.vehicle,
    required this.renter,
    required this.schedule,
    required this.netEarning,
    required this.status,
    this.onInspect,
    this.onTrackGps,
    this.onApproveExtension,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(bookingNumber, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AppColors.darkNavy)),
              StatusBadge(status: status),
            ],
          ),
          const Divider(height: 16),
          Text(vehicle, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.darkNavy)),
          const SizedBox(height: 2),
          Text(renter, style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          const SizedBox(height: 2),
          Text(schedule, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.trustBlue)),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Host Net Share (80%)', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                  Text(CurrencyFormatter.format(netEarning), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.successGreen)),
                ],
              ),
              Row(
                children: [
                  if (onTrackGps != null)
                    IconButton(
                      icon: const Icon(Icons.gps_fixed_rounded, color: AppColors.primaryOrange),
                      onPressed: onTrackGps,
                    ),
                  if (onInspect != null)
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryOrange,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: onInspect,
                      child: Text(
                        status == 'ACTIVE' ? 'Return Inspect' : 'Pickup Inspect',
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
