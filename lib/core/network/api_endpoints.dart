/// Exact API endpoints specified in Section 9 of the CountryDrive specification.
/// Base URL: {API_BASE_URL}/api/v1
class ApiEndpoints {
  // Auth
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String googleAuth = '/auth/google';
  static const String sendOtp = '/auth/send-otp';
  static const String verifyOtp = '/auth/verify-otp';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  static const String changePassword = '/auth/change-password';
  static const String me = '/auth/me';

  // Vehicles & Discovery (User)
  static const String vehicles = '/vehicles';
  static const String vehiclesNearby = '/vehicles/nearby';
  static String vehicleDetail(String id) => '/vehicles/$id';
  static String vehicleReviews(String id) => '/vehicles/$id/reviews';
  static const String banners = '/banners';
  static String bannersByPosition(String position) => '/banners/position/$position';
  static const String offers = '/offers';
  static const String validateCoupon = '/coupons/validate';

  // Bookings
  static const String bookings = '/bookings';
  static const String myBookings = '/bookings/my-bookings';
  static const String wishlist = '/users/wishlist';
  static const String rentals = '/rentals';
  static String bookingDetail(String id) => '/bookings/$id';
  static const String bookingQuote = '/bookings/quote';
  static String cancelBooking(String id) => '/bookings/$id/cancel';
  static String cancellationQuote(String id) => '/bookings/$id/cancellation-quote';
  static String extensionQuote(String id) => '/bookings/$id/extension-quote';
  static String requestExtension(String id) => '/bookings/$id/request-extension';
  static const String verifyExtensionPayment = '/bookings/extensions/verify-payment';
  static String extensionStatus(String extensionId) => '/bookings/extensions/$extensionId';
  static String approveExtension(String id) => '/bookings/extensions/$id/approve'; // Host

  // Payments
  static const String createPaymentOrder = '/payments/create-order';
  static const String verifyPayment = '/payments/verify';
  static String paymentDetail(String id) => '/payments/$id';
  static String paymentByBooking(String bookingId) => '/payments/booking/$bookingId';

  // Rentals & Trips
  static String rentalDetail(String bookingId) => '/rentals/$bookingId';
  static String rentalGpsLatest(String bookingId) => '/rentals/$bookingId/gps/latest';
  static String rentalGpsHistory(String bookingId) => '/rentals/$bookingId/gps/history';
  static String rentalReviews(String bookingId) => '/rentals/$bookingId/reviews';
  static String rentalPickup(String bookingId) => '/rentals/$bookingId/pickup';
  static String rentalReturn(String bookingId) => '/rentals/$bookingId/return';
  static String rentalDisputes(String bookingId) => '/rentals/$bookingId/disputes';
  static String respondToReview(String id) => '/reviews/$id/response'; // Host

  // Wallet
  static const String wallet = '/wallet';
  static const String walletTransactions = '/wallet/transactions';
  static const String walletAddMoney = '/wallet/add-money';
  static const String walletVerifyPayment = '/wallet/verify-payment';
  static const String walletWithdraw = '/wallet/withdraw';

  // Subscriptions & Recurring
  static const String subscriptionPlans = '/subscriptions/plans';
  static String subscriptionPlanDetail(String id) => '/subscriptions/plans/$id';
  static const String mySubscription = '/subscriptions/my-subscription';
  static const String createSubscriptionOrder = '/subscriptions/create-order';
  static const String verifySubscriptionPayment = '/subscriptions/verify-payment';
  static String cancelSubscription(String id) => '/subscriptions/$id/cancel';

  static const String recurringBookings = '/recurring-bookings';
  static String recurringBookingDetail(String id) => '/recurring-bookings/$id';
  static String pauseRecurringBooking(String id) => '/recurring-bookings/$id/pause';
  static String resumeRecurringBooking(String id) => '/recurring-bookings/$id/resume';

  // KYC
  static const String kycStatus = '/kyc/status';
  static const String kycDetails = '/kyc/details';
  static const String kycDocuments = '/kyc/documents';
  static const String kycSelfie = '/kyc/selfie';
  static const String kycCheckEligibility = '/kyc/check-eligibility';
  static const String kycSubmit = '/kyc/submit';
  static String deleteKycDocument(String docId) => '/kyc/documents/$docId';

  // Support & Disputes
  static const String supportTickets = '/support/tickets';
  static String supportTicketDetail(String id) => '/support/tickets/$id';
  static String supportTicketMessages(String id) => '/support/tickets/$id/messages';
  static const String disputes = '/disputes';
  static String disputeDetail(String id) => '/disputes/$id';
  static String disputeEvidence(String id) => '/disputes/$id/evidence';
  static String disputeMessages(String id) => '/disputes/$id/messages';

  // Notifications
  static const String notifications = '/notifications';
  static const String notificationsUnreadCount = '/notifications/unread-count';
  static String markNotificationRead(String id) => '/notifications/$id/read';
  static const String markAllNotificationsRead = '/notifications/read-all';

  // Uploads
  static const String presignedUrl = '/uploads/presigned-url';

  // Host Fleet
  static const String hostMyListings = '/vehicles/my-listings';
  static String hostVehicleStatus(String id) => '/vehicles/$id/status';
  static String hostVehiclePhotos(String id, [String? photoId]) =>
      photoId != null ? '/vehicles/$id/photos/$photoId' : '/vehicles/$id/photos';
  static String hostVehicleDocuments(String id, [String? docId]) =>
      docId != null ? '/vehicles/$id/documents/$docId' : '/vehicles/$id/documents';

  // Host Money & Settlements
  static const String hostEarnings = '/owner/earnings';
  static const String hostPayables = '/owner/payables';
  static const String hostWithdrawalHistory = '/owner/withdrawal-history';
  static String hostPayoutAccounts([String? id]) =>
      id != null ? '/owner/payout-accounts/$id' : '/owner/payout-accounts';
  static const String hostWithdrawalRequest = '/owner/withdrawal-request';
}
