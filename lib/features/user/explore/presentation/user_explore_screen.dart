import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_retry.dart';
import '../../../../core/widgets/skeleton_card.dart';
import '../../../../core/widgets/vehicle_card.dart';
import '../../vehicles/presentation/vehicle_providers.dart';

class UserExploreScreen extends ConsumerStatefulWidget {
  const UserExploreScreen({super.key});

  @override
  ConsumerState<UserExploreScreen> createState() => _UserExploreScreenState();
}

class _UserExploreScreenState extends ConsumerState<UserExploreScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showFilterModal() {
    final currentFilter = ref.read(vehiclesFilterProvider);
    double selectedPrice = currentFilter.maxPrice ?? 5000.0;
    String? selectedFuel = currentFilter.fuelType;
    String? selectedTransmission = currentFilter.transmission;
    String selectedSort = currentFilter.sortBy;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Filter Vehicles', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const Divider(),
                  const SizedBox(height: 8),

                  // Max Price Slider
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Max Daily Rate', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.darkNavy)),
                      Text(CurrencyFormatter.format(selectedPrice), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.primaryOrange)),
                    ],
                  ),
                  Slider(
                    value: selectedPrice,
                    min: 500.0,
                    max: 10000.0,
                    divisions: 19,
                    activeColor: AppColors.primaryOrange,
                    onChanged: (val) => setModalState(() => selectedPrice = val),
                  ),

                  const SizedBox(height: 12),

                  // Fuel Type
                  const Text('Fuel Type', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.darkNavy)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: ['PETROL', 'DIESEL', 'ELECTRIC', 'CNG'].map((fuel) {
                      final isSel = selectedFuel == fuel;
                      return ChoiceChip(
                        label: Text(fuel),
                        selected: isSel,
                        selectedColor: AppColors.primaryOrange,
                        labelStyle: TextStyle(color: isSel ? Colors.white : AppColors.darkNavy, fontWeight: FontWeight.w700, fontSize: 11),
                        onSelected: (sel) => setModalState(() => selectedFuel = sel ? fuel : null),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 12),

                  // Transmission
                  const Text('Transmission', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.darkNavy)),
                  const SizedBox(height: 8),
                  Row(
                    children: ['MANUAL', 'AUTOMATIC'].map((trans) {
                      final isSel = selectedTransmission == trans;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(trans),
                          selected: isSel,
                          selectedColor: AppColors.darkNavy,
                          labelStyle: TextStyle(color: isSel ? Colors.white : AppColors.darkNavy, fontWeight: FontWeight.w700, fontSize: 11),
                          onSelected: (sel) => setModalState(() => selectedTransmission = sel ? trans : null),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 20),

                  // Apply Button
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryOrange,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      ref.read(vehiclesFilterProvider.notifier).update((s) => s.copyWith(
                        maxPrice: selectedPrice,
                        fuelType: selectedFuel,
                        transmission: selectedTransmission,
                        sortBy: selectedSort,
                      ));
                      Navigator.pop(context);
                    },
                    child: const Text('Apply Filters', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final vehiclesAsync = ref.watch(vehiclesListProvider);
    final filter = ref.watch(vehiclesFilterProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Explore Fleet', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
        actions: [
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.tune_rounded, color: AppColors.darkNavy),
                if (filter.fuelType != null || filter.transmission != null || filter.maxPrice != null)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(color: AppColors.primaryOrange, shape: BoxShape.circle),
                    ),
                  ),
              ],
            ),
            onPressed: _showFilterModal,
          ),
        ],
      ),
      body: Column(
        children: [
          // Search input & active category bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchController,
              onChanged: (val) {
                ref.read(vehiclesFilterProvider.notifier).update((s) => s.copyWith(searchQuery: val));
              },
              decoration: InputDecoration(
                hintText: 'Search Hyundai, Thar, Swift, Royal Enfield...',
                prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textSecondary),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          ref.read(vehiclesFilterProvider.notifier).update((s) => s.copyWith(searchQuery: ''));
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),

          // Vehicle List
          Expanded(
            child: vehiclesAsync.when(
              data: (vehicles) {
                if (vehicles.isEmpty) {
                  return EmptyState(
                    icon: Icons.directions_car_outlined,
                    title: 'No Vehicles Found',
                    message: 'Try adjusting your search query, city or applied filters.',
                    actionLabel: 'Reset Filters',
                    onAction: () {
                      _searchController.clear();
                      ref.read(vehiclesFilterProvider.notifier).state = const VehicleFilterState();
                    },
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 14,
                    mainAxisExtent: 272,
                  ),
                  itemCount: vehicles.length,
                  itemBuilder: (context, index) {
                    final vehicle = vehicles[index];
                    return VehicleCard(
                      vehicle: vehicle,
                      isCompact: true,
                      onTap: () {
                        context.push('/user/vehicle/${vehicle.id}');
                      },
                    );
                  },
                );
              },
              loading: () => GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 14,
                  mainAxisExtent: 272,
                ),
                itemCount: 6,
                itemBuilder: (context, index) => const SkeletonCard(height: 272),
              ),
              error: (err, stack) => ErrorRetry(
                message: 'Failed to load fleet. Please check network connection.',
                onRetry: () => ref.refresh(vehiclesListProvider),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
