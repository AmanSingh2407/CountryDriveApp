import 'booking_models.dart';

abstract class BookingRepository {
  Future<PriceQuoteModel> getQuote({
    required String vehicleId,
    required DateTime startDate,
    required DateTime endDate,
    String? couponCode,
    bool useWallet = false,
  });

  Future<BookingModel> createBooking({
    required String vehicleId,
    required DateTime startDate,
    required DateTime endDate,
    required String deliveryType, // 'HUB_PICKUP' or 'HOME_DELIVERY'
    String? deliveryAddress,
    String? couponCode,
    bool useWallet = false,
  });

  Future<List<BookingModel>> getMyBookings();

  Future<BookingModel> getBookingDetails(String bookingId);

  Future<void> cancelBooking(String bookingId, String reason);

  Future<void> requestExtension(String bookingId, DateTime newEndDate);

  Future<void> submitInspection({
    required String bookingId,
    required String inspectionType, // 'PICKUP' or 'RETURN'
    required int odometerReading,
    required int fuelPercent,
    required List<String> photoUrls,
    String? notes,
    Map<String, dynamic>? damageReport,
  });
}
