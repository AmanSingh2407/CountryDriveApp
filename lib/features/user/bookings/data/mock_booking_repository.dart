import '../../vehicles/domain/vehicle_model.dart';
import '../domain/booking_models.dart';
import '../domain/booking_repository.dart';

class MockBookingRepository implements BookingRepository {
  final List<BookingModel> _bookings = [
    BookingModel(
      id: 'b100',
      bookingNumber: 'CD-2024-9841',
      vehicleId: 'v0',
      vehicle: const VehicleModel(
        id: 'v0',
        make: 'TVS',
        model: 'Jupiter',
        variant: '125',
        category: 'SCOOTY',
        vehicleType: 'TWO_WHEELER',
        fuelType: 'PETROL',
        transmission: 'AUTOMATIC',
        seatingCapacity: 2,
        color: 'White',
        manufacturingYear: 2024,
        registrationNumber: 'DL-03-CD-1122',
        hourlyRate: 59.0,
        dailyRate: 590.0,
        securityDeposit: 1000.0,
        includedKm: 150,
        extraKmRate: 4.0,
        extraHourRate: 59.0,
        rating: 4.9,
        totalReviews: 64,
        totalTrips: 120,
        primaryImageUrl: 'assets/images/Modern White Scooter Product Render.png',
        images: ['assets/images/Modern White Scooter Product Render.png'],
        city: 'Delhi NCR',
        locationAddress: 'Karol Bagh Metro Hub, New Delhi',
        hostName: 'Suresh Kumar',
        hostPhone: '+919876543215',
        isVerified: true,
        description: 'Brand new TVS Jupiter 125 scooter. Extremely comfortable city commuter with front fuel filling and USB charging.',
      ),
      startDate: DateTime.now().subtract(const Duration(hours: 4)),
      endDate: DateTime.now().add(const Duration(hours: 20)),
      status: 'ACTIVE',
      totalAmount: 1490.0,
      securityDeposit: 1000.0,
      pickupAddress: 'Karol Bagh Metro Hub, New Delhi',
      customerName: 'Aarav Gupta',
      customerPhone: '+919876543210',
      isPickupDone: true,
      isReturnDone: false,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    BookingModel(
      id: 'b101',
      bookingNumber: 'CD-2024-9842',
      vehicleId: 'v1',
      vehicle: const VehicleModel(
        id: 'v1',
        make: 'Hyundai',
        model: 'Creta',
        variant: 'SX (O) Turbo',
        category: 'SUV',
        vehicleType: 'CAR',
        fuelType: 'PETROL',
        transmission: 'AUTOMATIC',
        seatingCapacity: 5,
        color: 'Polar White',
        manufacturingYear: 2024,
        registrationNumber: 'DL-01-AB-1234',
        hourlyRate: 180.0,
        dailyRate: 2400.0,
        securityDeposit: 3000.0,
        includedKm: 300,
        extraKmRate: 14.0,
        extraHourRate: 180.0,
        rating: 4.9,
        totalReviews: 28,
        totalTrips: 42,
        primaryImageUrl: 'assets/images/White Modern SUV Studio Render.png',
        images: ['assets/images/White Modern SUV Studio Render.png'],
        city: 'Delhi NCR',
        locationAddress: 'Connaught Place Metro Hub, New Delhi',
        hostName: 'Vikram Sharma',
        hostPhone: '+919876543211',
        isVerified: true,
        description: 'Brand new 2024 Hyundai Creta Turbo with panoramic sunroof, ventilated seats and Bose audio.',
      ),
      startDate: DateTime.now().add(const Duration(days: 1)),
      endDate: DateTime.now().add(const Duration(days: 2)),
      status: 'ACTIVE',
      totalAmount: 2931.0,
      securityDeposit: 3000.0,
      pickupAddress: 'Connaught Place Metro Hub, New Delhi',
      customerName: 'Aarav Gupta',
      customerPhone: '+919876543210',
      isPickupDone: true,
      isReturnDone: false,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    BookingModel(
      id: 'b102',
      bookingNumber: 'CD-2024-9912',
      vehicleId: 'v2',
      vehicle: const VehicleModel(
        id: 'v2',
        make: 'Mahindra',
        model: 'Thar',
        variant: 'LX 4x4 Hard Top',
        category: 'SUV',
        vehicleType: 'CAR',
        fuelType: 'DIESEL',
        transmission: 'AUTOMATIC',
        seatingCapacity: 4,
        color: 'Napoli Black',
        manufacturingYear: 2024,
        registrationNumber: 'HR-26-DQ-5678',
        hourlyRate: 240.0,
        dailyRate: 3200.0,
        securityDeposit: 5000.0,
        includedKm: 300,
        extraKmRate: 16.0,
        extraHourRate: 240.0,
        rating: 4.9,
        totalReviews: 38,
        totalTrips: 54,
        primaryImageUrl: 'assets/images/Glossy Black Off-Road SUV on White.png',
        images: ['assets/images/Glossy Black Off-Road SUV on White.png'],
        city: 'Delhi NCR',
        locationAddress: 'Cyber Hub Rapid Metro, Gurugram',
        hostName: 'Rahul Verma',
        hostPhone: '+919876543212',
        isVerified: true,
        description: 'Iconic 4x4 off-road SUV with 4-wheel drive, touchscreen infotainment and all-terrain capabilities.',
      ),
      startDate: DateTime.now().add(const Duration(days: 2)),
      endDate: DateTime.now().add(const Duration(days: 4)),
      status: 'CONFIRMED',
      totalAmount: 7650.0,
      securityDeposit: 5000.0,
      pickupAddress: 'Cyber Hub Rapid Metro, Gurugram',
      customerName: 'Aarav Gupta',
      customerPhone: '+919876543210',
      isPickupDone: false,
      isReturnDone: false,
      createdAt: DateTime.now().subtract(const Duration(hours: 12)),
    ),
    BookingModel(
      id: 'b103',
      bookingNumber: 'CD-2024-8501',
      vehicleId: 'v3',
      vehicle: const VehicleModel(
        id: 'v3',
        make: 'Maruti Suzuki',
        model: 'Ertiga',
        variant: 'ZXi Smart Hybrid',
        category: 'HATCHBACK',
        vehicleType: 'CAR',
        fuelType: 'PETROL',
        transmission: 'MANUAL',
        seatingCapacity: 7,
        color: 'Arctic White',
        manufacturingYear: 2023,
        registrationNumber: 'UP-16-CD-9988',
        hourlyRate: 140.0,
        dailyRate: 1800.0,
        securityDeposit: 2500.0,
        includedKm: 300,
        extraKmRate: 11.0,
        extraHourRate: 140.0,
        rating: 4.7,
        totalReviews: 45,
        totalTrips: 76,
        primaryImageUrl: 'assets/images/White Suzuki MPV Studio Showcase1.png',
        images: ['assets/images/White Suzuki MPV Studio Showcase1.png'],
        city: 'Delhi NCR',
        locationAddress: 'Sector 18 Hub, Noida',
        hostName: 'Pooja Aggarwal',
        hostPhone: '+919876543213',
        isVerified: true,
        description: 'Spacious and reliable 7-seater MPV with smart hybrid technology and great fuel efficiency.',
      ),
      startDate: DateTime.now().subtract(const Duration(days: 5)),
      endDate: DateTime.now().subtract(const Duration(days: 3)),
      status: 'COMPLETED',
      totalAmount: 4340.0,
      securityDeposit: 2500.0,
      pickupAddress: 'Sector 18 Hub, Noida',
      customerName: 'Aarav Gupta',
      customerPhone: '+919876543210',
      isPickupDone: true,
      isReturnDone: true,
      createdAt: DateTime.now().subtract(const Duration(days: 6)),
    ),
  ];

  @override
  Future<PriceQuoteModel> getQuote({
    required String vehicleId,
    required DateTime startDate,
    required DateTime endDate,
    String? couponCode,
    bool useWallet = false,
  }) async {
    await Future.delayed(const Duration(milliseconds: 200));
    double discount = 0.0;
    if (couponCode != null && couponCode.toUpperCase() == 'COUNTRYFIRST') {
      discount = 500.0;
    }
    double walletApplied = useWallet ? 250.0 : 0.0;

    return PriceQuoteModel.calculate(
      dailyRate: 2400.0,
      deposit: 3000.0,
      start: startDate,
      end: endDate,
      discount: discount,
      walletApplied: walletApplied,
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
    await Future.delayed(const Duration(milliseconds: 400));
    final newBooking = BookingModel(
      id: 'b${DateTime.now().millisecondsSinceEpoch}',
      bookingNumber: 'CD-2024-${DateTime.now().millisecondsSinceEpoch % 10000}',
      vehicleId: vehicleId,
      startDate: startDate,
      endDate: endDate,
      status: 'CONFIRMED',
      totalAmount: 2931.0,
      securityDeposit: 3000.0,
      pickupAddress: deliveryAddress ?? 'Connaught Place Metro Hub, New Delhi',
      customerName: 'Aarav Gupta',
      customerPhone: '+919876543210',
      createdAt: DateTime.now(),
    );
    _bookings.insert(0, newBooking);
    return newBooking;
  }

  @override
  Future<List<BookingModel>> getMyBookings() async {
    await Future.delayed(const Duration(milliseconds: 250));
    return List<BookingModel>.from(_bookings);
  }

  @override
  Future<BookingModel> getBookingDetails(String bookingId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _bookings.firstWhere(
      (b) => b.id == bookingId,
      orElse: () => _bookings.first,
    );
  }

  @override
  Future<void> cancelBooking(String bookingId, String reason) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx != -1) {
      final old = _bookings[idx];
      _bookings[idx] = BookingModel(
        id: old.id,
        bookingNumber: old.bookingNumber,
        vehicleId: old.vehicleId,
        vehicle: old.vehicle,
        startDate: old.startDate,
        endDate: old.endDate,
        status: 'CANCELLED',
        totalAmount: old.totalAmount,
        securityDeposit: old.securityDeposit,
        pickupAddress: old.pickupAddress,
        customerName: old.customerName,
        customerPhone: old.customerPhone,
        isPickupDone: old.isPickupDone,
        isReturnDone: old.isReturnDone,
        cancellationReason: reason,
        refundAmount: old.totalAmount * 0.9,
        createdAt: old.createdAt,
      );
    }
  }

  @override
  Future<void> requestExtension(String bookingId, DateTime newEndDate) async {
    await Future.delayed(const Duration(milliseconds: 300));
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
    await Future.delayed(const Duration(milliseconds: 400));
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx != -1) {
      final old = _bookings[idx];
      if (inspectionType == 'PICKUP') {
        _bookings[idx] = BookingModel(
          id: old.id,
          bookingNumber: old.bookingNumber,
          vehicleId: old.vehicleId,
          vehicle: old.vehicle,
          startDate: old.startDate,
          endDate: old.endDate,
          status: 'ACTIVE',
          totalAmount: old.totalAmount,
          securityDeposit: old.securityDeposit,
          pickupAddress: old.pickupAddress,
          customerName: old.customerName,
          customerPhone: old.customerPhone,
          isPickupDone: true,
          isReturnDone: false,
          createdAt: old.createdAt,
        );
      } else {
        _bookings[idx] = BookingModel(
          id: old.id,
          bookingNumber: old.bookingNumber,
          vehicleId: old.vehicleId,
          vehicle: old.vehicle,
          startDate: old.startDate,
          endDate: old.endDate,
          status: 'COMPLETED',
          totalAmount: old.totalAmount,
          securityDeposit: old.securityDeposit,
          pickupAddress: old.pickupAddress,
          customerName: old.customerName,
          customerPhone: old.customerPhone,
          isPickupDone: true,
          isReturnDone: true,
          createdAt: old.createdAt,
        );
      }
    }
  }
}
