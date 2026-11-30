import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/skeleton_card.dart';
import 'vehicle_providers.dart';

class UserWishlistScreen extends ConsumerWidget {
  const UserWishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedAsync = ref.watch(savedVehiclesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Saved Vehicles', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
      ),
      body: savedAsync.when(
        data: (vehicles) {
          if (vehicles.isEmpty) {
            return EmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'No Saved Vehicles',
              message: 'Tap the heart icon on any car or bike to save it for quick booking later.',
              actionLabel: 'Explore Vehicles',
              onAction: () => context.push('/user/explore'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: vehicles.length,
            itemBuilder: (context, index) {
              final v = vehicles[index];
              return AppCard(
                margin: const EdgeInsets.only(bottom: 12),
                onTap: () => context.push('/user/vehicle/${v.id}'),
                child: Row(
                  children: [
                    Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        color: AppColors.softOrange,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        v.vehicleType == 'CAR' ? Icons.directions_car_rounded : Icons.two_wheeler_rounded,
                        color: AppColors.primaryOrange,
                        size: 36,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            v.displayName,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.darkNavy),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${v.transmission} • ${v.fuelType}',
                            style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${CurrencyFormatter.format(v.dailyRate)} / day',
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: AppColors.primaryOrange),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.favorite_rounded, color: AppColors.errorRed),
                      onPressed: () {
                        ref.read(vehicleRepositoryProvider).toggleSaveVehicle(v.id);
                        ref.invalidate(savedVehiclesProvider);
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
        loading: () => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: 3,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) => const SkeletonCard(height: 80),
        ),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
