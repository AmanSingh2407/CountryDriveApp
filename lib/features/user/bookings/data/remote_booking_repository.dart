import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../domain/booking_models.dart';
import '../domain/booking_repository.dart';

class RemoteBookingRepository implements BookingRepository {
  final DioClient _dioClient;

  RemoteBookingRepository(this._dioClient);

  @override
  Future<PriceQuoteModel> getQuote({
    required String vehicleId,
    required DateTime startDate,
    required DateTime endDate,
    String? couponCode,
    bool useWallet = false,
  }) async {
    final payload = <String, dynamic>{
      'vehicleId': vehicleId,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'useWallet': useWallet,
    };
    if (couponCode != null) payload['couponCode'] = couponCode;

    final response = await _dioClient.post(
      '${ApiEndpoints.bookings}/quote',
      data: payload,
    );

    final raw = response.data;
    Map<String, dynamic> data = {};
    if (raw is Map) {
      if (raw['data'] is Map) {
        data = Map<String, dynamic>.from(raw['data']);
      } else {
        data = Map<String, dynamic>.from(raw);
      }
    }

    return PriceQuoteModel(
      baseRental: double.tryParse(data['baseRental']?.toString() ?? '2000') ?? 2000.0,
      days: int.tryParse(data['days']?.toString() ?? '1') ?? 1,
      hours: int.tryParse(data['hours']?.toString() ?? '24') ?? 24,
      platformFee: double.tryParse(data['platformFee']?.toString() ?? '99') ?? 99.0,
      gstAmount: double.tryParse(data['gstAmount']?.toString() ?? '360') ?? 360.0,
      securityDeposit: double.tryParse(data['securityDeposit']?.toString() ?? '3000') ?? 3000.0,
      couponDiscount: double.tryParse(data['couponDiscount']?.toString() ?? '0') ?? 0.0,
      walletDeduction: double.tryParse(data['walletDeduction']?.toString() ?? '0') ?? 0.0,
      totalAmount: double.tryParse(data['totalAmount']?.toString() ?? '5459') ?? 5459.0,
    );
  }

  @override
  Future<BookingModel> createBooking({
    required String vehicleId,
    required DateTime startDate,
    required DateTime endDate,
    required String deliveryType,
    String? deliveryAddress,
    String? couponCode,
    bool useWallet = false,
  }) async {
    final payload = <String, dynamic>{
      'vehicleId': vehicleId,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'deliveryType': deliveryType,
      'useWallet': useWallet,
    };
    if (deliveryAddress != null) payload['deliveryAddress'] = deliveryAddress;
    if (couponCode != null) payload['couponCode'] = couponCode;

    final response = await _dioClient.post(
      ApiEndpoints.bookings,
      data: payload,
    );

    final raw = response.data;
    Map<String, dynamic> data = {};
    if (raw is Map) {
      if (raw['data'] is Map) {
        data = Map<String, dynamic>.from(raw['data']);
      } else {
        data = Map<String, dynamic>.from(raw);
      }
    }
    return BookingModel.fromJson(data);
  }

  @override
  Future<List<BookingModel>> getMyBookings() async {
    final response = await _dioClient.get(ApiEndpoints.myBookings);
    final raw = response.data;
    List<dynamic> items = [];
    if (raw is List) {
      items = raw;
    } else if (raw is Map) {
      if (raw['data'] is List) {
        items = raw['data'];
      } else if (raw['data'] is Map && raw['data']['items'] is List) {
        items = raw['data']['items'];
      }
    }
    return items.map((e) => BookingModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  @override
  Future<BookingModel> getBookingDetails(String bookingId) async {
    final response = await _dioClient.get('${ApiEndpoints.bookings}/$bookingId');
    final raw = response.data;
    Map<String, dynamic> data = {};
    if (raw is Map) {
      if (raw['data'] is Map) {
        data = Map<String, dynamic>.from(raw['data']);
      } else {
        data = Map<String, dynamic>.from(raw);
      }
    }
    return BookingModel.fromJson(data);
  }

  @override
  Future<void> cancelBooking(String bookingId, String reason) async {
    await _dioClient.post(
      '${ApiEndpoints.bookings}/$bookingId/cancel',
      data: {'reason': reason},
    );
  }

  @override
  Future<void> requestExtension(String bookingId, DateTime newEndDate) async {
    await _dioClient.post(
      '${ApiEndpoints.bookings}/$bookingId/extend',
      data: {'newEndDate': newEndDate.toIso8601String()},
    );
  }

  @override
  Future<void> submitInspection({
    required String bookingId,
    required String inspectionType,
    required int odometerReading,
    required int fuelPercent,
    required List<String> photoUrls,
    String? notes,
    Map<String, dynamic>? damageReport,
  }) async {
    final endpoint = inspectionType == 'PICKUP'
        ? '${ApiEndpoints.rentals}/$bookingId/pickup'
        : '${ApiEndpoints.rentals}/$bookingId/return';

    final payload = <String, dynamic>{
      'odometerReading': odometerReading,
      'fuelPercent': fuelPercent,
      'photos': photoUrls,
    };
    if (notes != null) payload['notes'] = notes;
    if (damageReport != null) payload['damageReport'] = damageReport;

    await _dioClient.post(
      endpoint,
      data: payload,
    );
  }
}
