import '../../vehicles/domain/vehicle_model.dart';

class PriceQuoteModel {
  final double baseRental;
  final int days;
  final int hours;
  final double platformFee;
  final double gstAmount;
  final double securityDeposit;
  final double couponDiscount;
  final double walletDeduction;
  final double totalAmount;

  const PriceQuoteModel({
    required this.baseRental,
    required this.days,
    required this.hours,
    this.platformFee = 99.0,
    required this.gstAmount,
    required this.securityDeposit,
    this.couponDiscount = 0.0,
    this.walletDeduction = 0.0,
    required this.totalAmount,
  });

  factory PriceQuoteModel.calculate({
    required double dailyRate,
    required double deposit,
    required DateTime start,
    required DateTime end,
    double discount = 0.0,
    double walletApplied = 0.0,
  }) {
    final diff = end.difference(start);
    int days = diff.inDays;
    int remHours = diff.inHours % 24;
    if (remHours > 0 || days == 0) days += 1;

    final base = dailyRate * days;
    const platform = 99.0;
    final taxable = (base + platform) - discount;
    final gst = (taxable > 0 ? taxable : 0.0) * 0.18;
    final total = taxable + gst + deposit - walletApplied;

    return PriceQuoteModel(
      baseRental: base,
      days: days,
      hours: diff.inHours,
      platformFee: platform,
      gstAmount: gst,
      securityDeposit: deposit,
      couponDiscount: discount,
      walletDeduction: walletApplied,
      totalAmount: total > 0 ? total : 0.0,
    );
  }
}

class BookingModel {
  final String id;
  final String bookingNumber;
  final String vehicleId;
  final VehicleModel? vehicle;
  final DateTime startDate;
  final DateTime endDate;
  final String status; // PENDING, CONFIRMED, ACTIVE, RETURN_PENDING, COMPLETED, CANCELLED
  final double totalAmount;
  final double securityDeposit;
  final String pickupAddress;
  final String customerName;
  final String customerPhone;
  final bool isPickupDone;
  final bool isReturnDone;
  final String? cancellationReason;
  final double? refundAmount;
  final DateTime createdAt;

  const BookingModel({
    required this.id,
    required this.bookingNumber,
    required this.vehicleId,
    this.vehicle,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.totalAmount,
    required this.securityDeposit,
    required this.pickupAddress,
    required this.customerName,
    required this.customerPhone,
    this.isPickupDone = false,
    this.isReturnDone = false,
    this.cancellationReason,
    this.refundAmount,
    required this.createdAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      bookingNumber: json['bookingNumber']?.toString() ?? 'CD-${DateTime.now().millisecondsSinceEpoch}',
      vehicleId: json['vehicleId']?.toString() ?? json['vehicle']?['id']?.toString() ?? '',
      vehicle: json['vehicle'] != null ? VehicleModel.fromJson(Map<String, dynamic>.from(json['vehicle'])) : null,
      startDate: DateTime.tryParse(json['startDate']?.toString() ?? '') ?? DateTime.now(),
      endDate: DateTime.tryParse(json['endDate']?.toString() ?? '') ?? DateTime.now().add(const Duration(days: 1)),
      status: (json['status']?.toString() ?? 'CONFIRMED').toUpperCase(),
      totalAmount: double.tryParse(json['totalAmount']?.toString() ?? '0') ?? 0.0,
      securityDeposit: double.tryParse(json['securityDeposit']?.toString() ?? '0') ?? 0.0,
      pickupAddress: json['pickupAddress']?.toString() ?? 'CountryDrive Hub',
      customerName: json['customerName']?.toString() ?? 'Valued Customer',
      customerPhone: json['customerPhone']?.toString() ?? '+919876543210',
      isPickupDone: json['isPickupDone'] == true,
      isReturnDone: json['isReturnDone'] == true,
      cancellationReason: json['cancellationReason']?.toString(),
      refundAmount: double.tryParse(json['refundAmount']?.toString() ?? ''),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}
