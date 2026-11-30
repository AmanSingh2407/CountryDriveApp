import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/models/user_role.dart';
import '../../core/router/app_routes.dart';
import '../../features/shared/auth/presentation/auth_controller.dart';
import '../../features/shared/auth/presentation/forgot_password_screen.dart';
import '../../features/shared/auth/presentation/login_screen.dart';
import '../../features/shared/auth/presentation/onboarding_screen.dart';
import '../../features/shared/auth/presentation/register_screen.dart';
import '../../features/shared/auth/presentation/splash_screen.dart';
import '../../features/shared/inspections/presentation/digital_inspection_screen.dart';
import '../../features/shared/kyc/presentation/user_kyc_screen.dart';
import '../../features/shared/legal/presentation/legal_pages_screen.dart';
import '../../features/shared/notifications/presentation/notifications_screen.dart';
import '../../features/shared/support/presentation/support_screen.dart';
import '../../features/user/bookings/domain/booking_models.dart';
import '../../features/user/bookings/presentation/booking_checkout_screen.dart';
import '../../features/user/bookings/presentation/booking_detail_screen.dart';
import '../../features/user/bookings/presentation/booking_success_screen.dart';
import '../../features/user/bookings/presentation/live_trip_screen.dart';
import '../../features/user/explore/presentation/user_explore_screen.dart';
import '../../features/user/navigation/presentation/user_shell_screen.dart';
import '../../features/user/profile/presentation/edit_profile_screen.dart';
import '../../features/user/vehicles/presentation/vehicle_detail_screen.dart';
import '../../features/user/wallet/presentation/wallet_screen.dart';
import '../../features/vendor/bookings/presentation/vendor_gps_tracker_screen.dart';
import '../../features/vendor/fleet/presentation/add_vehicle_wizard_screen.dart';
import '../../features/vendor/landing/presentation/host_landing_screen.dart';
import '../../features/vendor/navigation/presentation/vendor_shell_screen.dart';
import '../../features/vendor/reviews/presentation/vendor_reviews_screen.dart';
import '../../features/vendor/settlements/presentation/vendor_settlement_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authControllerProvider);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    redirect: (BuildContext context, GoRouterState state) {
      final isLoading = authState.isLoading;
      final user = authState.value;
      final isSplash = state.matchedLocation == AppRoutes.splash;
      final isAuthRoute = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.register ||
          state.matchedLocation == AppRoutes.onboarding ||
          state.matchedLocation == AppRoutes.forgotPassword;

      if (isLoading) {
        return isSplash ? null : AppRoutes.splash;
      }

      // Unauthenticated
      if (user == null) {
        return isAuthRoute ? null : AppRoutes.onboarding;
      }

      // Authenticated with role routing
      if (isSplash || isAuthRoute) {
        return user.role == UserRole.host ? AppRoutes.vendorDashboard : AppRoutes.userHome;
      }

      // Prevent customer from entering vendor root paths
      if (user.role == UserRole.customer && state.matchedLocation == AppRoutes.vendorDashboard) {
        return AppRoutes.userHome;
      }

      // Prevent host from entering user root paths
      if (user.role == UserRole.host && state.matchedLocation == AppRoutes.userHome) {
        return AppRoutes.vendorDashboard;
      }

      return null;
    },
    routes: [
      // Splash & Auth
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final role = extra?['role'] as UserRole? ?? UserRole.customer;
          return LoginScreen(initialRole: role);
        },
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final role = extra?['role'] as UserRole? ?? UserRole.customer;
          return RegisterScreen(initialRole: role);
        },
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final phone = extra?['phone'] as String?;
          return ForgotPasswordScreen(initialPhone: phone);
        },
      ),

      // Customer Shell & Screens
      GoRoute(
        path: AppRoutes.userHome,
        builder: (context, state) => const UserShellScreen(initialIndex: 0),
      ),
      GoRoute(
        path: AppRoutes.userExplore,
        builder: (context, state) => const UserExploreScreen(),
      ),
      GoRoute(
        path: AppRoutes.userBookings,
        builder: (context, state) => const UserShellScreen(initialIndex: 2),
      ),
      GoRoute(
        path: AppRoutes.userSaved,
        builder: (context, state) => const UserShellScreen(initialIndex: 3),
      ),
      GoRoute(
        path: AppRoutes.userProfile,
        builder: (context, state) => const UserShellScreen(initialIndex: 4),
      ),

      // User Flows
      GoRoute(
        path: AppRoutes.vehicleDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'v1';
          return VehicleDetailScreen(vehicleId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.bookingFlow,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'v1';
          return BookingCheckoutScreen(vehicleId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.bookingSuccess,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final booking = extra?['booking'] as BookingModel?;
          return BookingSuccessScreen(booking: booking);
        },
      ),
      GoRoute(
        path: AppRoutes.bookingDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'b101';
          final extra = state.extra as Map<String, dynamic>?;
          final booking = extra?['booking'] as BookingModel?;
          return BookingDetailScreen(bookingId: id, initialBooking: booking);
        },
      ),
      GoRoute(
        path: AppRoutes.activeRental,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final booking = extra?['booking'] as BookingModel? ??
              BookingModel(
                id: 'b101',
                bookingNumber: 'CD-2024-9841',
                vehicleId: 'v1',
                startDate: DateTime.now(),
                endDate: DateTime.now().add(const Duration(hours: 12)),
                status: 'ACTIVE',
                totalAmount: 2931.0,
                securityDeposit: 3000.0,
                pickupAddress: 'Connaught Place Metro Hub, New Delhi',
                customerName: 'Aarav Gupta',
                customerPhone: '+919876543210',
                createdAt: DateTime.now(),
              );
          return LiveTripScreen(booking: booking);
        },
      ),
      GoRoute(
        path: AppRoutes.userInspection,
        builder: (context, state) {
          final bookingId = state.pathParameters['bookingId'] ?? 'b101';
          final extra = state.extra as Map<String, dynamic>?;
          final type = extra?['type'] as String? ?? 'PICKUP';
          return DigitalInspectionScreen(bookingId: bookingId, inspectionType: type);
        },
      ),
      GoRoute(
        path: AppRoutes.userWallet,
        builder: (context, state) => const WalletScreen(),
      ),
      GoRoute(
        path: AppRoutes.userKyc,
        builder: (context, state) => const UserKycScreen(isHost: false),
      ),
      GoRoute(
        path: AppRoutes.editProfile,
        builder: (context, state) => const EditProfileScreen(),
      ),

      // Host Shell & Screens
      GoRoute(
        path: AppRoutes.vendorDashboard,
        builder: (context, state) => const VendorShellScreen(initialIndex: 0),
      ),
      GoRoute(
        path: AppRoutes.vendorLanding,
        builder: (context, state) => const HostLandingScreen(),
      ),
      GoRoute(
        path: AppRoutes.vendorVehicles,
        builder: (context, state) => const VendorShellScreen(initialIndex: 1),
      ),
      GoRoute(
        path: AppRoutes.vendorBookings,
        builder: (context, state) => const VendorShellScreen(initialIndex: 2),
      ),
      GoRoute(
        path: AppRoutes.vendorEarnings,
        builder: (context, state) => const VendorShellScreen(initialIndex: 3),
      ),
      GoRoute(
        path: AppRoutes.vendorMore,
        builder: (context, state) => const VendorShellScreen(initialIndex: 4),
      ),

      // Vendor Flows
      GoRoute(
        path: AppRoutes.vendorAddVehicle,
        builder: (context, state) => const AddVehicleWizardScreen(),
      ),
      GoRoute(
        path: AppRoutes.vendorInspection,
        builder: (context, state) {
          final bookingId = state.pathParameters['bookingId'] ?? 'b101';
          final extra = state.extra as Map<String, dynamic>?;
          final type = extra?['type'] as String? ?? 'PICKUP';
          return DigitalInspectionScreen(bookingId: bookingId, inspectionType: type);
        },
      ),
      GoRoute(
        path: AppRoutes.vendorSettlements,
        builder: (context, state) => const VendorSettlementScreen(),
      ),
      GoRoute(
        path: AppRoutes.vendorKyc,
        builder: (context, state) => const UserKycScreen(isHost: true),
      ),
      GoRoute(
        path: AppRoutes.vendorReviews,
        builder: (context, state) => const VendorReviewsScreen(),
      ),
      GoRoute(
        path: AppRoutes.vendorGpsTracker,
        builder: (context, state) {
          final bookingId = state.pathParameters['bookingId'] ?? 'b101';
          return VendorGpsTrackerScreen(bookingId: bookingId);
        },
      ),

      // Shared Routes
      GoRoute(
        path: AppRoutes.support,
        builder: (context, state) => const SupportScreen(),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: AppRoutes.legal,
        builder: (context, state) => const LegalPagesScreen(),
      ),
    ],
  );
});
