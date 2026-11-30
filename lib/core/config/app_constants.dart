class AppConstants {
  static const String appName = 'CountryDrive';
  static const String appVersion = '3.0.0';

  // Storage Keys
  static const String keyAccessToken = 'cd_access_token';
  static const String keyRefreshToken = 'cd_refresh_token';
  static const String keyUserRole = 'cd_user_role';
  static const String keyUserId = 'cd_user_id';
  static const String keyOnboardingCompleted = 'cd_onboarding_completed';
  static const String keyActivePanel = 'cd_active_panel';
  static const String keySavedCity = 'cd_saved_city';

  // Timeouts & Durations
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 15);

  // Business Defaults
  static const double platformFee = 99.0;
  static const double gstRate = 0.18;
  static const double hostRevenueShare = 0.80; // 80% Host
  static const double platformRevenueShare = 0.20; // 20% CountryDrive
  static const int minBookingHours = 1;
  static const int maxBookingDays = 90;
  static const int defaultNearbyRadiusKm = 25;

  // Phone Validation
  static const String defaultCountryCode = '+91';
  static const int phoneMinLength = 10;
  static const int phoneMaxLength = 15;
}
