class HostDashboardStats {
  final int totalVehicles;
  final int activeRentals;
  final int upcomingBookings;
  final int pendingInspections;
  final double monthlyEarnings;
  final double pendingSettlement;
  final double hostRating;

  const HostDashboardStats({
    this.totalVehicles = 3,
    this.activeRentals = 1,
    this.upcomingBookings = 2,
    this.pendingInspections = 1,
    this.monthlyEarnings = 48500.0,
    this.pendingSettlement = 12400.0,
    this.hostRating = 4.9,
  });

  factory HostDashboardStats.fromJson(Map<String, dynamic> json) {
    return HostDashboardStats(
      totalVehicles: int.tryParse(json['totalVehicles']?.toString() ?? '3') ?? 3,
      activeRentals: int.tryParse(json['activeRentals']?.toString() ?? '1') ?? 1,
      upcomingBookings: int.tryParse(json['upcomingBookings']?.toString() ?? '2') ?? 2,
      pendingInspections: int.tryParse(json['pendingInspections']?.toString() ?? '1') ?? 1,
      monthlyEarnings: double.tryParse(json['monthlyEarnings']?.toString() ?? '48500') ?? 48500.0,
      pendingSettlement: double.tryParse(json['pendingSettlement']?.toString() ?? '12400') ?? 12400.0,
      hostRating: double.tryParse(json['hostRating']?.toString() ?? '4.9') ?? 4.9,
    );
  }
}

class PayoutAccountModel {
  final String id;
  final String bankName;
  final String accountHolder;
  final String accountNumber;
  final String ifscCode;
  final String? upiId;
  final bool isDefault;

  const PayoutAccountModel({
    required this.id,
    required this.bankName,
    required this.accountHolder,
    required this.accountNumber,
    required this.ifscCode,
    this.upiId,
    this.isDefault = true,
  });

  String get maskedAccount {
    if (accountNumber.length <= 4) return accountNumber;
    return '${accountNumber.substring(0, 2)}••••${accountNumber.substring(accountNumber.length - 4)}';
  }
}
