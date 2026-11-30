import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/city_picker_sheet.dart';
import '../../../../core/widgets/date_time_picker_sheet.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/skeleton_card.dart';
import '../../../../core/widgets/vehicle_card.dart';
import '../../vehicles/presentation/vehicle_providers.dart';

class UserHomeScreen extends ConsumerStatefulWidget {
  const UserHomeScreen({super.key});

  @override
  ConsumerState<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends ConsumerState<UserHomeScreen> {
  String _selectedCity = 'Delhi NCR';
  DateTime _pickupDateTime = DateTime.now().add(const Duration(hours: 2));
  DateTime _returnDateTime = DateTime.now().add(const Duration(days: 1, hours: 2));
  String _selectedVehicleType = 'ALL';

  void _showCityPicker() {
    CityPickerSheet.show(
      context: context,
      currentCity: _selectedCity,
      onCitySelected: (city) {
        setState(() => _selectedCity = city);
        ref.read(vehiclesFilterProvider.notifier).update((state) => state.copyWith(city: city));
      },
    );
  }

  void _showPickupPicker() {
    DateTimePickerSheet.show(
      context: context,
      title: 'Select Pickup Date & Time',
      initialDateTime: _pickupDateTime,
      onDateTimeSelected: (dt) {
        setState(() {
          _pickupDateTime = dt;
          if (_returnDateTime.isBefore(_pickupDateTime)) {
            _returnDateTime = _pickupDateTime.add(const Duration(days: 1));
          }
        });
      },
    );
  }

  void _showReturnPicker() {
    DateTimePickerSheet.show(
      context: context,
      title: 'Select Return Date & Time',
      initialDateTime: _returnDateTime,
      minDateTime: _pickupDateTime.add(const Duration(hours: 4)),
      onDateTimeSelected: (dt) {
        setState(() => _returnDateTime = dt);
      },
    );
  }

  void _navigateToExploreWithCategory(String category) {
    ref.read(vehiclesFilterProvider.notifier).update((state) => state.copyWith(
      category: category,
      city: _selectedCity,
    ));
    context.push(AppRoutes.userExplore);
  }

  @override
  Widget build(BuildContext context) {
    final bannersAsync = ref.watch(bannersProvider);
    final vehiclesAsync = ref.watch(vehiclesListProvider);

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
              child: const Icon(Icons.directions_car_filled_rounded, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 8),
            RichText(
              text: const TextSpan(
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                children: [
                  TextSpan(text: 'Country', style: TextStyle(color: AppColors.darkNavy)),
                  TextSpan(text: 'Drive', style: TextStyle(color: AppColors.primaryOrange)),
                ],
              ),
            ),
          ],
        ),
        actions: [
          // City Quick Select
          GestureDetector(
            onTap: _showCityPicker,
            child: Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.softOrange,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.primaryOrange.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.location_on_rounded, color: AppColors.primaryOrange, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    _selectedCity,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkNavy,
                    ),
                  ),
                  const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.darkNavy, size: 16),
                ],
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(bannersProvider);
          ref.invalidate(vehiclesListProvider);
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Booking Search Bar Box
              AppCard(
                padding: const EdgeInsets.all(16),
                border: Border.all(color: AppColors.borderLight, width: 1.5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Vehicle Type Switcher
                    Row(
                      children: [
                        _TypeTabPill(
                          title: 'All Fleet',
                          icon: Icons.all_inclusive_rounded,
                          isSelected: _selectedVehicleType == 'ALL',
                          onTap: () {
                            setState(() => _selectedVehicleType = 'ALL');
                            ref.read(vehiclesFilterProvider.notifier).update((s) => s.copyWith(vehicleType: 'ALL'));
                          },
                        ),
                        const SizedBox(width: 8),
                        _TypeTabPill(
                          title: 'Cars',
                          icon: Icons.directions_car_rounded,
                          isSelected: _selectedVehicleType == 'CAR',
                          onTap: () {
                            setState(() => _selectedVehicleType = 'CAR');
                            ref.read(vehiclesFilterProvider.notifier).update((s) => s.copyWith(vehicleType: 'CAR'));
                          },
                        ),
                        const SizedBox(width: 8),
                        _TypeTabPill(
                          title: 'Bikes / Scooty',
                          icon: Icons.two_wheeler_rounded,
                          isSelected: _selectedVehicleType == 'TWO_WHEELER',
                          onTap: () {
                            setState(() => _selectedVehicleType = 'TWO_WHEELER');
                            ref.read(vehiclesFilterProvider.notifier).update((s) => s.copyWith(vehicleType: 'TWO_WHEELER'));
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Pickup & Return Pickers
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: _showPickupPicker,
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.borderLight),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.calendar_today_rounded, size: 12, color: AppColors.primaryOrange),
                                      const SizedBox(width: 4),
                                      Text('PICKUP', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.textSecondary)),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    DateFormatter.formatDate(_pickupDateTime),
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.darkNavy),
                                  ),
                                  Text(
                                    DateFormatter.formatTime(_pickupDateTime),
                                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward_rounded, color: AppColors.textSecondary, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: GestureDetector(
                            onTap: _showReturnPicker,
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.borderLight),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.calendar_month_rounded, size: 12, color: AppColors.primaryOrange),
                                      const SizedBox(width: 4),
                                      Text('RETURN', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.textSecondary)),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    DateFormatter.formatDate(_returnDateTime),
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.darkNavy),
                                  ),
                                  Text(
                                    DateFormatter.formatTime(_returnDateTime),
                                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Search CTA Button
                    PrimaryButton(
                      title: 'Find Available Vehicles',
                      icon: Icons.search_rounded,
                      onPressed: () {
                        ref.read(vehiclesFilterProvider.notifier).update((state) => state.copyWith(
                          city: _selectedCity,
                          vehicleType: _selectedVehicleType,
                        ));
                        context.push(AppRoutes.userExplore);
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Promotional Banner Section
              bannersAsync.when(
                data: (banners) => SizedBox(
                  height: 110,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: banners.length,
                    separatorBuilder: (context, index) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final b = banners[index];
                      return Container(
                        width: MediaQuery.of(context).size.width * 0.85,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.darkNavy, Color(0xFF1E3A5F)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    b.title,
                                    style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    b.subtitle,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: Colors.white70, fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.primaryOrange,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.local_offer_rounded, color: Colors.white, size: 24),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                loading: () => const SkeletonCard(height: 100),
                error: (error, stackTrace) => const SizedBox.shrink(),
              ),

              const SizedBox(height: 24),

              // Categories Grid / Row
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Browse by Category', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
                ],
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _CategoryChipItem(
                      title: 'SUVs',
                      icon: Icons.airport_shuttle_rounded,
                      onTap: () => _navigateToExploreWithCategory('SUV'),
                    ),
                    _CategoryChipItem(
                      title: 'Sedans',
                      icon: Icons.directions_car_rounded,
                      onTap: () => _navigateToExploreWithCategory('SEDAN'),
                    ),
                    _CategoryChipItem(
                      title: 'Hatchbacks',
                      icon: Icons.time_to_leave_rounded,
                      onTap: () => _navigateToExploreWithCategory('HATCHBACK'),
                    ),
                    _CategoryChipItem(
                      title: 'Bikes',
                      icon: Icons.motorcycle_rounded,
                      onTap: () => _navigateToExploreWithCategory('BIKE'),
                    ),
                    _CategoryChipItem(
                      title: 'Scooties',
                      icon: Icons.two_wheeler_rounded,
                      onTap: () => _navigateToExploreWithCategory('SCOOTY'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Top Picks Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Top Rated Fleet Near You', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
                  GestureDetector(
                    onTap: () => context.push(AppRoutes.userExplore),
                    child: const Text('View All', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primaryOrange)),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              vehiclesAsync.when(
                data: (vehicles) => SizedBox(
                  height: 330,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    clipBehavior: Clip.none,
                    itemCount: vehicles.length,
                    separatorBuilder: (context, index) => const SizedBox(width: 14),
                    itemBuilder: (context, index) {
                      final v = vehicles[index];
                      return VehicleCard(
                        vehicle: v,
                        width: 220,
                        isCompact: true,
                        onTap: () {
                          context.push('/user/vehicle/${v.id}');
                        },
                      );
                    },
                  ),
                ),
                loading: () => SizedBox(
                  height: 330,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: 3,
                    separatorBuilder: (context, index) => const SizedBox(width: 14),
                    itemBuilder: (context, index) => const SizedBox(
                      width: 220,
                      child: SkeletonCard(height: 330),
                    ),
                  ),
                ),
                error: (e, stackTrace) => Center(child: Text('Failed to load fleet: $e')),
              ),

              const SizedBox(height: 20),

              // Why CountryDrive Section
              const Text('Why Rent with CountryDrive?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
              const SizedBox(height: 12),
              const _WhyFeatureCard(
                icon: Icons.verified_user_rounded,
                title: '100% Verified Fleet',
                description: 'Every vehicle undergoes strict physical and documentation checks before entering our fleet.',
              ),
              const SizedBox(height: 8),
              const _WhyFeatureCard(
                icon: Icons.speed_rounded,
                title: 'Zero Hidden Charges',
                description: 'Transparent hourly & daily rates with GST and mandatory commercial insurance included.',
              ),
              const SizedBox(height: 8),
              const _WhyFeatureCard(
                icon: Icons.support_agent_rounded,
                title: '24x7 Roadside Assistance',
                description: 'On-demand mechanical help and roadside support throughout your trip across India.',
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeTabPill extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _TypeTabPill({
    required this.title,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.darkNavy : AppColors.background,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? AppColors.darkNavy : AppColors.borderLight,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, size: 16, color: isSelected ? Colors.white : AppColors.textSecondary),
              const SizedBox(height: 4),
              Text(
                title,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.white : AppColors.darkNavy,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryChipItem extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _CategoryChipItem({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.primaryOrange),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.darkNavy),
            ),
          ],
        ),
      ),
    );
  }
}

class _WhyFeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _WhyFeatureCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.softOrange,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.primaryOrange, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
                const SizedBox(height: 2),
                Text(description, style: TextStyle(fontSize: 11, color: AppColors.textSecondary, height: 1.3)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
