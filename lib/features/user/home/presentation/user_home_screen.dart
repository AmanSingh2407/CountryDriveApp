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
import 'widgets/video_player_modal.dart';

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
  final ScrollController _reviewsScrollController = ScrollController();

  @override
  void dispose() {
    _reviewsScrollController.dispose();
    super.dispose();
  }

  void _scrollReviews(bool forward) {
    if (!_reviewsScrollController.hasClients) return;
    final current = _reviewsScrollController.offset;
    final target = forward ? current + 300 : current - 300;
    _reviewsScrollController.animateTo(
      target.clamp(0.0, _reviewsScrollController.position.maxScrollExtent),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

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
                  height: 275,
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
                  height: 275,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: 3,
                    separatorBuilder: (context, index) => const SizedBox(width: 14),
                    itemBuilder: (context, index) => const SizedBox(
                      width: 220,
                      child: SkeletonCard(height: 275),
                    ),
                  ),
                ),
                error: (e, stackTrace) => Center(child: Text('Failed to load fleet: $e')),
              ),

              const SizedBox(height: 28),

              // Testimonials Section ("What Our Customers Say" from website)
              _buildTestimonialsSection(),

              const SizedBox(height: 28),

              // Video Spotlight Section ("Experience CountryDrive")
              _buildVideoSection(),

              const SizedBox(height: 28),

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

  Widget _buildTestimonialsSection() {
    const testimonials = [
      _CustomerReview(
        name: 'Aman Singh',
        role: 'Delhi • Weekend Traveler',
        avatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150&auto=format&fit=crop&q=80',
        rating: 5,
        review: 'Super easy booking process and well-maintained vehicles. Loved the service! Saved almost 40% on hourly rates.',
      ),
      _CustomerReview(
        name: 'Nancy Singh',
        role: 'Noida • Marketing Professional',
        avatarUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150&auto=format&fit=crop&q=80',
        rating: 5,
        review: 'Rented a scooter for my daily office commute. Affordable, clean, and hassle free. The EV option was super quiet!',
      ),
      _CustomerReview(
        name: 'Amit Verma',
        role: 'Gurgaon • Business Owner',
        avatarUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150&auto=format&fit=crop&q=80',
        rating: 5,
        review: 'Used an MPV for a family road trip to Rishikesh. Spacious seats, clean interiors, and friendly vendor. Five stars!',
      ),
      _CustomerReview(
        name: 'Sneha Patel',
        role: 'Bangalore • IT Consultant',
        avatarUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150&auto=format&fit=crop&q=80',
        rating: 5,
        review: 'Instant KYC verification and key handoff within 10 minutes. CountryDrive is our trusted choice for all road trips!',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header Row with Title & Arrow Controls
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF3E8),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'TESTIMONIALS',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            color: AppColors.primaryOrange,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'What Our Customers Say',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: AppColors.darkNavy,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'Real experiences from riders who love Country Drive',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Row(
              children: [
                _ReviewArrowBtn(
                  icon: Icons.arrow_back_rounded,
                  onTap: () => _scrollReviews(false),
                ),
                const SizedBox(width: 8),
                _ReviewArrowBtn(
                  icon: Icons.arrow_forward_rounded,
                  onTap: () => _scrollReviews(true),
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 14),

        // Horizontal Carousel of Testimonial Cards
        SizedBox(
          height: 190,
          child: ListView.separated(
            controller: _reviewsScrollController,
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            clipBehavior: Clip.none,
            itemCount: testimonials.length,
            separatorBuilder: (context, index) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final item = testimonials[index];
              return _TestimonialCard(review: item);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildVideoSection() {
    const featuredVideo = VideoItem(
      title: 'Experience CountryDrive: Complete Rental Tour',
      subtitle: 'Watch how easy it is to find, verify, and drive your favorite car or bike across India with zero hidden charges.',
      durationStr: '02:15',
      totalSeconds: 135,
      thumbnailAsset: 'assets/banners/Golden Mountain Valley Highway at Sunset.png',
      tag: 'FEATURED TOUR',
      chapters: [
        VideoChapter(startSeconds: 0, title: 'Search & Pick Vehicle by City', timestamp: '00:00'),
        VideoChapter(startSeconds: 30, title: 'Instant 2-Minute Paperless KYC', timestamp: '00:30'),
        VideoChapter(startSeconds: 65, title: 'Doorstep Drop & Key Handover', timestamp: '01:05'),
        VideoChapter(startSeconds: 100, title: '24x7 Roadside Assistance & Return', timestamp: '01:40'),
      ],
    );

    const videoClips = [
      VideoItem(
        title: 'How Instant KYC Works',
        subtitle: 'Upload Driving Licence & Aadhaar in 60 seconds with instant automated verification.',
        durationStr: '00:45',
        totalSeconds: 45,
        thumbnailAsset: 'assets/banners/Banner1.png',
        tag: 'TUTORIAL',
        chapters: [
          VideoChapter(startSeconds: 0, title: 'Take Licence Photo', timestamp: '00:00'),
          VideoChapter(startSeconds: 20, title: 'Instant OCR & Face Match', timestamp: '00:20'),
          VideoChapter(startSeconds: 35, title: 'Ready to Drive', timestamp: '00:35'),
        ],
      ),
      VideoItem(
        title: 'Mountain Roadtrip in Thar 4x4',
        subtitle: 'Conquering the scenic mountain highways of Manali and Ladakh with 4x4 SUV rental.',
        durationStr: '02:10',
        totalSeconds: 130,
        thumbnailAsset: 'assets/banners/find-vehicle-banner1.png',
        tag: 'TRAVEL VLOG',
        chapters: [
          VideoChapter(startSeconds: 0, title: 'Starting from Chandigarh', timestamp: '00:00'),
          VideoChapter(startSeconds: 45, title: 'Tough Mountain Terrains', timestamp: '00:45'),
          VideoChapter(startSeconds: 95, title: 'Reaching Rohtang Pass', timestamp: '01:35'),
        ],
      ),
      VideoItem(
        title: 'Host Your Fleet & Earn Monthly',
        subtitle: 'Turn your idle car or two-wheeler into steady monthly income up to ₹45,000.',
        durationStr: '01:15',
        totalSeconds: 75,
        thumbnailAsset: 'assets/images/vendor-hero.png',
        tag: 'EARN WITH US',
        chapters: [
          VideoChapter(startSeconds: 0, title: 'List Your Vehicle Details', timestamp: '00:00'),
          VideoChapter(startSeconds: 25, title: 'Set Custom Rates & Availability', timestamp: '00:25'),
          VideoChapter(startSeconds: 50, title: 'Automatic Weekly Payouts', timestamp: '00:50'),
        ],
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF3E8),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.play_circle_fill_rounded, size: 12, color: AppColors.primaryOrange),
                            SizedBox(width: 4),
                            Text(
                              'WATCH & EXPLORE',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                color: AppColors.primaryOrange,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Experience CountryDrive in Action',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: AppColors.darkNavy,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'Watch how easy it is to book, unlock, and travel across India',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // Featured Cinematic Video Card
        Container(
          height: 210,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1A0F172A),
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(
              children: [
                // Background Poster
                Positioned.fill(
                  child: Image.asset(
                    featuredVideo.thumbnailAsset,
                    fit: BoxFit.cover,
                  ),
                ),

                // Dark Vignette
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.25),
                          Colors.black.withValues(alpha: 0.8),
                        ],
                      ),
                    ),
                  ),
                ),

                // Top Badges
                Positioned(
                  top: 14,
                  left: 14,
                  right: 14,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: Color(0xFFEF4444),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'FEATURED TOUR',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: const Text(
                          '2:15 MIN • 4K HD',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Center Glowing Play Button
                Center(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => VideoPlayerModal.show(context, featuredVideo),
                      borderRadius: BorderRadius.circular(35),
                      child: Container(
                        width: 66,
                        height: 66,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.primaryOrange, Color(0xFFFF9500)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2.5),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryOrange.withValues(alpha: 0.55),
                              blurRadius: 20,
                              spreadRadius: 3,
                            ),
                          ],
                        ),
                        child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 40),
                      ),
                    ),
                  ),
                ),

                // Bottom Content
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 14,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        featuredVideo.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        featuredVideo.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),

                // Whole card tap trigger
                Positioned.fill(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => VideoPlayerModal.show(context, featuredVideo),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Quick Video Clips
        const Text(
          'Quick Video Guides',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: AppColors.darkNavy,
          ),
        ),
        const SizedBox(height: 10),

        SizedBox(
          height: 140,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            clipBehavior: Clip.none,
            itemCount: videoClips.length,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final clip = videoClips[index];
              return Container(
                width: 175,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0A0F172A),
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    children: [
                      // Clip Thumbnail
                      Positioned.fill(
                        child: Image.asset(
                          clip.thumbnailAsset,
                          fit: BoxFit.cover,
                        ),
                      ),

                      // Vignette overlay
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.85),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Duration Badge on Top Right
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            clip.durationStr,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),

                      // Play Icon + Title at Bottom
                      Positioned(
                        left: 10,
                        right: 10,
                        bottom: 10,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: AppColors.primaryOrange,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 12),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    clip.tag,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              clip.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                height: 1.25,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Tap trigger
                      Positioned.fill(
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => VideoPlayerModal.show(context, clip),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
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

class _CustomerReview {
  final String name;
  final String role;
  final String avatarUrl;
  final int rating;
  final String review;

  const _CustomerReview({
    required this.name,
    required this.role,
    required this.avatarUrl,
    required this.rating,
    required this.review,
  });
}

class _ReviewArrowBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ReviewArrowBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x060F172A),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, size: 16, color: AppColors.darkNavy),
      ),
    );
  }
}

class _TestimonialCard extends StatelessWidget {
  final _CustomerReview review;

  const _TestimonialCard({required this.review});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 290,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080F172A),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Author Header
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primaryOrange, width: 2),
                ),
                child: ClipOval(
                  child: Image.network(
                    review.avatarUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: const Color(0xFFFFF3E8),
                      child: Center(
                        child: Text(
                          review.name[0],
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: AppColors.primaryOrange,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkNavy,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      review.role,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Star Rating
          Row(
            children: List.generate(
              review.rating,
              (index) => const Icon(
                Icons.star_rounded,
                size: 18,
                color: Color(0xFFF59E0B),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Review Body Text
          Expanded(
            child: Text(
              review.review,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.4,
                fontWeight: FontWeight.w500,
                color: Color(0xFF334155),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
