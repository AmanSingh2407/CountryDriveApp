class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';

  // User Panel Shell & Tabs
  static const String userHome = '/user';
  static const String userExplore = '/user/explore';
  static const String userBookings = '/user/bookings';
  static const String userSaved = '/user/saved';
  static const String userProfile = '/user/profile';

  // User Flow
  static const String vehicleDetail = '/user/vehicle/:id';
  static const String bookingFlow = '/user/booking/:id';
  static const String bookingSuccess = '/user/booking-success';
  static const String bookingDetail = '/user/bookings/:id';
  static const String activeRental = '/user/rental/:bookingId';
  static const String userInspection = '/user/inspection/:bookingId';
  static const String userWallet = '/user/wallet';
  static const String userKyc = '/user/kyc';
  static const String editProfile = '/user/profile/edit';

  // Vendor Panel Shell & Tabs
  static const String vendorLanding = '/vendor/landing';
  static const String vendorDashboard = '/vendor';
  static const String vendorVehicles = '/vendor/vehicles';
  static const String vendorBookings = '/vendor/bookings';
  static const String vendorEarnings = '/vendor/earnings';
  static const String vendorMore = '/vendor/more';

  // Vendor Flow
  static const String vendorAddVehicle = '/vendor/vehicles/add';
  static const String vendorInspection = '/vendor/inspection/:bookingId';
  static const String vendorSettlements = '/vendor/settlements';
  static const String vendorKyc = '/vendor/kyc';
  static const String vendorReviews = '/vendor/reviews';
  static const String vendorGpsTracker = '/vendor/tracker/:bookingId';

  // Shared
  static const String support = '/shared/support';
  static const String notifications = '/shared/notifications';
  static const String legal = '/shared/legal';
}
