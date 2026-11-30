import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_retry.dart';
import '../../../../core/widgets/skeleton_card.dart';
import '../../../../core/widgets/status_badge.dart';
import '../domain/booking_models.dart';
import 'booking_providers.dart';

class UserBookingsScreen extends ConsumerStatefulWidget {
  const UserBookingsScreen({super.key});

  @override
  ConsumerState<UserBookingsScreen> createState() => _UserBookingsScreenState();
}

class _UserBookingsScreenState extends ConsumerState<UserBookingsScreen> with SingleTickerProviderStateMixin {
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

  @override
  Widget build(BuildContext context) {
    final bookingsAsync = ref.watch(myBookingsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Bookings', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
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
      body: bookingsAsync.when(
        data: (allBookings) {
          final active = allBookings.where((b) => b.status == 'ACTIVE').toList();
          final upcoming = allBookings.where((b) => b.status == 'CONFIRMED' || b.status == 'PENDING').toList();
          final completed = allBookings.where((b) => b.status == 'COMPLETED').toList();
          final cancelled = allBookings.where((b) => b.status == 'CANCELLED').toList();

          return TabBarView(
            controller: _tabController,
            children: [
              _BookingListView(bookings: active, emptyMessage: 'No active trips right now.'),
              _BookingListView(bookings: upcoming, emptyMessage: 'No upcoming bookings scheduled.'),
              _BookingListView(bookings: completed, emptyMessage: 'No completed rentals yet.'),
              _BookingListView(bookings: cancelled, emptyMessage: 'No cancelled bookings.'),
            ],
          );
        },
        loading: () => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: 3,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) => const SkeletonCard(height: 120),
        ),
        error: (err, _) => ErrorRetry(
          message: 'Failed to load bookings: $err',
          onRetry: () => ref.refresh(myBookingsProvider),
        ),
      ),
    );
  }
}

class _BookingListView extends StatelessWidget {
  final List<BookingModel> bookings;
  final String emptyMessage;

  const _BookingListView({required this.bookings, required this.emptyMessage});

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return EmptyState(
        icon: Icons.calendar_today_outlined,
        title: 'Empty List',
        message: emptyMessage,
        actionLabel: 'Explore Vehicles',
        onAction: () => context.go('/user/explore'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final b = bookings[index];
        final vehicle = b.vehicle;
        final isCar = vehicle?.vehicleType != 'TWO_WHEELER';

        // Resolve clean vehicle image: priority to vehicle's image, fallback to matched model render
        String resolvedImage = vehicle?.primaryImageUrl ?? '';
        if (resolvedImage.isEmpty || !resolvedImage.startsWith('assets/')) {
          final modelName = (vehicle?.model ?? '').toLowerCase();
          final makeName = (vehicle?.make ?? '').toLowerCase();
          if (modelName.contains('creta') || makeName.contains('hyundai')) {
            resolvedImage = 'assets/images/White Modern SUV Studio Render.png';
          } else if (modelName.contains('thar') || makeName.contains('mahindra')) {
            resolvedImage = 'assets/images/Glossy Black Off-Road SUV on White.png';
          } else if (modelName.contains('jupiter') || modelName.contains('scooty') || !isCar) {
            resolvedImage = 'assets/images/Modern White Scooter Product Render.png';
          } else {
            resolvedImage = 'assets/images/White Suzuki MPV Studio Showcase1.png';
          }
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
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
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              onTap: () {
                context.push('/user/bookings/${b.id}', extra: {'booking': b});
              },
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Top Row: Booking ID + Status Badge
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          b.bookingNumber,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0F172A),
                            letterSpacing: -0.2,
                          ),
                        ),
                        StatusBadge(status: b.status),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1, color: Color(0xFFF1F5F9)),
                    const SizedBox(height: 12),

                    // Middle Row: Real Vehicle Cutout Image + Details + Price
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Vehicle Real Cutout / Studio Render container
                        Container(
                          width: 82,
                          height: 64,
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFF1F5F9), width: 1.2),
                          ),
                          child: Center(
                            child: resolvedImage.startsWith('assets/')
                                ? Image.asset(
                                    resolvedImage,
                                    fit: BoxFit.contain,
                                    errorBuilder: (context, error, stackTrace) => Image.asset(
                                      'assets/images/White Modern SUV Studio Render.png',
                                      fit: BoxFit.contain,
                                    ),
                                  )
                                : Image.network(
                                    resolvedImage,
                                    fit: BoxFit.contain,
                                    errorBuilder: (context, error, stackTrace) => Image.asset(
                                      'assets/images/White Modern SUV Studio Render.png',
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(width: 14),

                        // Title & Rental Dates
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                vehicle?.displayName ?? 'Hyundai Creta SX (O) Turbo',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF0F172A),
                                  letterSpacing: -0.2,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${DateFormatter.formatDate(b.startDate)} - ${DateFormatter.formatDate(b.endDate)}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Total Price in Green
                        Text(
                          CurrencyFormatter.format(b.totalAmount),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF059669),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // Bottom Row: Action CTA Button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (b.status == 'ACTIVE')
                          Container(
                            height: 38,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFFA53B), Color(0xFFFF6F00)],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x33FF6F00),
                                  blurRadius: 8,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              onPressed: () {
                                context.push('/user/rental/${b.id}', extra: {'booking': b});
                              },
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Live Trip & Return',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    '→',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.2),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            onPressed: () {
                              context.push('/user/bookings/${b.id}', extra: {'booking': b});
                            },
                            child: const Text(
                              'View Details',
                              style: TextStyle(
                                color: Color(0xFF0F172A),
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
