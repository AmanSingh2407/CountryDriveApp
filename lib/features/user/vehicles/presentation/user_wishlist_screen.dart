import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/vehicle_image_helper.dart';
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
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            itemCount: vehicles.length,
            itemBuilder: (context, index) {
              final v = vehicles[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0A0F172A),
                      blurRadius: 12,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => context.push('/user/vehicle/${v.id}'),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          // Real Vehicle Studio Image Cutout
                          VehicleImageHelper.buildThumbnail(
                            imageUrl: v.primaryImageUrl,
                            vehicleType: v.vehicleType,
                            make: v.make,
                            model: v.model,
                            width: 86,
                            height: 68,
                          ),
                          const SizedBox(width: 14),

                          // Vehicle Info
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  v.displayName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.darkNavy,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${v.transmission} • ${v.fuelType}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textSecondary,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                RichText(
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: CurrencyFormatter.format(v.dailyRate),
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w900,
                                          color: AppColors.primaryOrange,
                                        ),
                                      ),
                                      const TextSpan(
                                        text: ' / day',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Heart Toggle Button
                          IconButton(
                            icon: const Icon(Icons.favorite_rounded, color: AppColors.errorRed, size: 24),
                            onPressed: () {
                              ref.read(vehicleRepositoryProvider).toggleSaveVehicle(v.id);
                              ref.invalidate(savedVehiclesProvider);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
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
