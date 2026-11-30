import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/status_badge.dart';
import '../domain/vendor_stats_models.dart';

class VendorDashboardScreen extends ConsumerWidget {
  const VendorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const stats = HostDashboardStats();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.primaryOrange,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.business_center_rounded, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 8),
            RichText(
              text: const TextSpan(
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                children: [
                  TextSpan(text: 'Host', style: TextStyle(color: AppColors.darkNavy)),
                  TextSpan(text: 'Partner', style: TextStyle(color: AppColors.primaryOrange)),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: AppColors.darkNavy),
            onPressed: () => context.push('/shared/notifications'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.delayed(const Duration(milliseconds: 300));
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Earnings Highlight Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.darkNavy, Color(0xFF1E3A5F)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Net Earnings (This Month)', style: TextStyle(color: Colors.white70, fontSize: 12)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.successGreen.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 14),
                              SizedBox(width: 2),
                              Text('4.9 Host Rating', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      CurrencyFormatter.format(stats.monthlyEarnings),
                      style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Pending Payout', style: TextStyle(color: Colors.white60, fontSize: 11)),
                            Text(CurrencyFormatter.format(stats.pendingSettlement), style: const TextStyle(color: AppColors.primaryOrange, fontWeight: FontWeight.w800, fontSize: 14)),
                          ],
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryOrange,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          ),
                          onPressed: () => context.push(AppRoutes.vendorSettlements),
                          child: const Text('Withdraw', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // KPI Stats Grid
              Row(
                children: [
                  Expanded(
                    child: _KpiTile(
                      title: 'My Fleet',
                      count: '${stats.totalVehicles} Vehicles',
                      icon: Icons.directions_car_rounded,
                      color: AppColors.trustBlue,
                      onTap: () => context.push(AppRoutes.vendorVehicles),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _KpiTile(
                      title: 'Active Trips',
                      count: '${stats.activeRentals} Running',
                      icon: Icons.speed_rounded,
                      color: AppColors.successGreen,
                      onTap: () => context.push(AppRoutes.vendorBookings),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _KpiTile(
                      title: 'Upcoming',
                      count: '${stats.upcomingBookings} Bookings',
                      icon: Icons.calendar_month_rounded,
                      color: AppColors.primaryOrange,
                      onTap: () => context.push(AppRoutes.vendorBookings),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _KpiTile(
                      title: 'Inspections',
                      count: '${stats.pendingInspections} Pending',
                      icon: Icons.checklist_rounded,
                      color: const Color(0xFFD97706),
                      onTap: () => context.push(AppRoutes.vendorBookings),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Quick Actions
              const Text('Quick Fleet Actions', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: PrimaryButton(
                      title: '+ Add Vehicle',
                      onPressed: () => context.push(AppRoutes.vendorAddVehicle),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.primaryOrange),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => context.push(AppRoutes.vendorLanding),
                      child: const Text('Earnings Calculator', style: TextStyle(color: AppColors.primaryOrange, fontWeight: FontWeight.w800, fontSize: 12)),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Recent Fleet Bookings
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Recent Rental Orders', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
                  GestureDetector(
                    onTap: () => context.push(AppRoutes.vendorBookings),
                    child: const Text('View All', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.primaryOrange, fontSize: 13)),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              AppCard(
                child: Column(
                  children: [
                    _RecentBookingRow(
                      vehicle: 'Hyundai Creta (DL-01-AB-1234)',
                      renter: 'Aarav Gupta (Masked: •••• 3210)',
                      netShare: '₹1,920.00 Net (80%)',
                      status: 'ACTIVE',
                    ),
                    const Divider(height: 16),
                    _RecentBookingRow(
                      vehicle: 'Tata Nexon EV (HR-26-DQ-5678)',
                      renter: 'Priya Sharma (Masked: •••• 9811)',
                      netShare: '₹2,080.00 Net (80%)',
                      status: 'CONFIRMED',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KpiTile extends StatelessWidget {
  final String title;
  final String count;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _KpiTile({
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
              Icon(icon, color: color, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          Text(count, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.darkNavy)),
        ],
      ),
    );
  }
}

class _RecentBookingRow extends StatelessWidget {
  final String vehicle;
  final String renter;
  final String netShare;
  final String status;

  const _RecentBookingRow({
    required this.vehicle,
    required this.renter,
    required this.netShare,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(vehicle, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AppColors.darkNavy)),
              const SizedBox(height: 2),
              Text(renter, style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              const SizedBox(height: 4),
              Text(netShare, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.successGreen)),
            ],
          ),
        ),
        StatusBadge(status: status),
      ],
    );
  }
}
