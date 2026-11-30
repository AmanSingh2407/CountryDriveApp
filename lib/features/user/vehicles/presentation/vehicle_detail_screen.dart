import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/toast_service.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/primary_button.dart';
import '../domain/vehicle_model.dart';
import 'vehicle_providers.dart';

class VehicleDetailScreen extends ConsumerStatefulWidget {
  final String vehicleId;

  const VehicleDetailScreen({super.key, required this.vehicleId});

  @override
  ConsumerState<VehicleDetailScreen> createState() => _VehicleDetailScreenState();
}

class _VehicleDetailScreenState extends ConsumerState<VehicleDetailScreen> {
  bool _isSaved = false;

  @override
  Widget build(BuildContext context) {
    final vehicleAsync = ref.watch(vehicleDetailProvider(widget.vehicleId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Vehicle Details', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
        actions: [
          IconButton(
            icon: Icon(
              _isSaved ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
              color: _isSaved ? AppColors.errorRed : AppColors.darkNavy,
            ),
            onPressed: () {
              setState(() => _isSaved = !_isSaved);
              ref.read(vehicleRepositoryProvider).toggleSaveVehicle(widget.vehicleId);
              ToastService.showSuccess(
                context,
                _isSaved ? 'Vehicle saved to your wishlist' : 'Removed from wishlist',
              );
            },
          ),
        ],
      ),
      body: vehicleAsync.when(
        data: (vehicle) => _buildContent(context, vehicle),
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primaryOrange)),
        error: (e, _) => Center(child: Text('Error loading vehicle: $e')),
      ),
    );
  }

  Widget _buildContent(BuildContext context, VehicleModel vehicle) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Vehicle Main Hero Graphic (Clean single box)
                Container(
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0A0F172A),
                        blurRadius: 14,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Center(
                            child: vehicle.primaryImageUrl.startsWith('assets/')
                                ? Image.asset(
                                    vehicle.primaryImageUrl,
                                    fit: BoxFit.contain,
                                    errorBuilder: (context, error, stackTrace) => Icon(
                                      vehicle.vehicleType == 'CAR' ? Icons.directions_car_rounded : Icons.two_wheeler_rounded,
                                      size: 80,
                                      color: AppColors.primaryOrange,
                                    ),
                                  )
                                : Icon(
                                    vehicle.vehicleType == 'CAR' ? Icons.directions_car_rounded : Icons.two_wheeler_rounded,
                                    size: 80,
                                    color: AppColors.primaryOrange,
                                  ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x2610B981),
                                blurRadius: 6,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Text(
                            'Popular',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Name, Rating & Hub
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            vehicle.displayName,
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.darkNavy),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Reg: ${vehicle.registrationNumber} • ${vehicle.manufacturingYear}',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.star_rounded, color: Color(0xFFD97706), size: 18),
                          const SizedBox(width: 4),
                          Text(
                            vehicle.rating.toStringAsFixed(1),
                            style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF92400E)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Key Specs Grid
                AppCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _SpecItem(icon: Icons.local_gas_station_rounded, label: 'Fuel', value: vehicle.fuelType),
                          _SpecItem(icon: Icons.settings_rounded, label: 'Transmission', value: vehicle.transmission),
                          _SpecItem(icon: Icons.airline_seat_recline_normal_rounded, label: 'Seats', value: '${vehicle.seatingCapacity} Seats'),
                          _SpecItem(icon: Icons.speed_rounded, label: 'Free KM', value: '${vehicle.includedKm} KM/day'),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Pricing Structure Details
                const Text('Transparent Pricing', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
                const SizedBox(height: 8),
                AppCard(
                  child: Column(
                    children: [
                      _PriceRow(title: 'Daily Rental Rate', value: CurrencyFormatter.format(vehicle.dailyRate)),
                      const Divider(height: 1),
                      _PriceRow(title: 'Refundable Security Deposit', value: CurrencyFormatter.format(vehicle.securityDeposit)),
                      const Divider(height: 1),
                      _PriceRow(title: 'Extra KM Charge', value: '${CurrencyFormatter.format(vehicle.extraKmRate)} / km'),
                      const Divider(height: 1),
                      _PriceRow(title: 'Extra Hour Charge', value: '${CurrencyFormatter.format(vehicle.extraHourRate)} / hr'),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Host Card
                const Text('Vehicle Host', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
                const SizedBox(height: 8),
                AppCard(
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: AppColors.softOrange,
                        radius: 22,
                        child: Text(
                          vehicle.hostName.isNotEmpty ? vehicle.hostName[0] : 'H',
                          style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.primaryOrange),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  vehicle.hostName,
                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.darkNavy),
                                ),
                                const SizedBox(width: 6),
                                const Icon(Icons.verified_rounded, color: AppColors.trustBlue, size: 16),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text('Verified CountryDrive Host Partner', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Location Hub
                const Text('Pickup Location', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
                const SizedBox(height: 8),
                AppCard(
                  child: Row(
                    children: [
                      const Icon(Icons.location_on_rounded, color: AppColors.primaryOrange, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(vehicle.city, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
                            Text(vehicle.locationAddress, style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),

        // Bottom Sticky Booking Bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 10,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: CurrencyFormatter.format(vehicle.dailyRate),
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.primaryOrange),
                            ),
                            TextSpan(
                              text: ' / day',
                              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '+ ${CurrencyFormatter.format(vehicle.securityDeposit)} deposit',
                        style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 160,
                  child: PrimaryButton(
                    title: 'Book Now',
                    onPressed: () {
                      context.push('/user/booking/${vehicle.id}');
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SpecItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _SpecItem({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primaryOrange, size: 22),
        const SizedBox(height: 6),
        Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
        Text(label, style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
      ],
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String title;
  final String value;

  const _PriceRow({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
          Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
        ],
      ),
    );
  }
}
