import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/toast_service.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/skeleton_card.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../user/vehicles/domain/vehicle_model.dart';
import '../../../user/vehicles/presentation/vehicle_providers.dart';

class VendorVehiclesScreen extends ConsumerWidget {
  const VendorVehiclesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehiclesAsync = ref.watch(vehiclesListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Hosted Fleet', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.primaryOrange, size: 28),
            onPressed: () => context.push(AppRoutes.vendorAddVehicle),
          ),
        ],
      ),
      body: vehiclesAsync.when(
        data: (vehicles) {
          if (vehicles.isEmpty) {
            return EmptyState(
              icon: Icons.directions_car_rounded,
              title: 'No Vehicles Listed Yet',
              message: 'List your idle car or two-wheeler to start earning 80% net revenue per rental.',
              actionLabel: '+ Add Your First Vehicle',
              onAction: () => context.push(AppRoutes.vendorAddVehicle),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: vehicles.length,
            itemBuilder: (context, index) {
              final vehicle = vehicles[index];
              return _HostVehicleFleetCard(vehicle: vehicle);
            },
          );
        },
        loading: () => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: 3,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) => const SkeletonCard(height: 150),
        ),
        error: (e, _) => Center(child: Text('Error loading fleet: $e')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primaryOrange,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Add Vehicle', style: TextStyle(fontWeight: FontWeight.w800, color: Colors.white)),
        onPressed: () => context.push(AppRoutes.vendorAddVehicle),
      ),
    );
  }
}

class _HostVehicleFleetCard extends StatefulWidget {
  final VehicleModel vehicle;

  const _HostVehicleFleetCard({required this.vehicle});

  @override
  State<_HostVehicleFleetCard> createState() => _HostVehicleFleetCardState();
}

class _HostVehicleFleetCardState extends State<_HostVehicleFleetCard> {
  late bool _isAvailable;

  @override
  void initState() {
    super.initState();
    _isAvailable = widget.vehicle.isAvailable;
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: AppColors.softOrange,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  widget.vehicle.vehicleType == 'CAR' ? Icons.directions_car_rounded : Icons.two_wheeler_rounded,
                  color: AppColors.primaryOrange,
                  size: 36,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            widget.vehicle.displayName,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.darkNavy),
                          ),
                        ),
                        StatusBadge(status: widget.vehicle.status),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${widget.vehicle.registrationNumber} • ${widget.vehicle.transmission} • ${widget.vehicle.fuelType}',
                      style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${CurrencyFormatter.format(widget.vehicle.dailyRate)} / day',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: AppColors.primaryOrange),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    _isAvailable ? 'Live on Marketplace' : 'Unavailable (Blocked)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _isAvailable ? AppColors.successGreen : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Switch(
                    value: _isAvailable,
                    activeThumbColor: AppColors.successGreen,
                    onChanged: (val) {
                      setState(() => _isAvailable = val);
                      ToastService.showSuccess(
                        context,
                        val ? 'Vehicle is now visible to customers' : 'Vehicle availability blocked',
                      );
                    },
                  ),
                ],
              ),
              TextButton.icon(
                onPressed: () {
                  ToastService.showSuccess(context, 'Document status: RC Valid, Insurance expires in 45 days.');
                },
                icon: const Icon(Icons.document_scanner_rounded, size: 14, color: AppColors.trustBlue),
                label: const Text('Docs & RC', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.trustBlue)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
