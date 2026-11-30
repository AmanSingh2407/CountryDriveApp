import 'package:country_drive/core/models/user_role.dart';

class UserSession {
  final String id;
  final String name;
  final String phone;
  final String? email;
  final UserRole role;
  final String kycStatus; // NOT_STARTED, PENDING, UNDER_REVIEW, VERIFIED, REJECTED
  final String? kycRejectionReason;
  final double walletBalance;
  final bool isHostApproved;
  final String? emergencyContact;
  final String? licenseNumber;

  const UserSession({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    required this.role,
    this.kycStatus = 'NOT_STARTED',
    this.kycRejectionReason,
    this.walletBalance = 0.0,
    this.isHostApproved = false,
    this.emergencyContact,
    this.licenseNumber,
  });

  bool get isKycVerified => kycStatus.toUpperCase() == 'VERIFIED';
  bool get isKycPending =>
      kycStatus.toUpperCase() == 'PENDING' || kycStatus.toUpperCase() == 'UNDER_REVIEW';
  bool get isKycRejected => kycStatus.toUpperCase() == 'REJECTED';

  factory UserSession.fromJson(Map<String, dynamic> json) {
    // Defensive extraction to support different backend key conventions
    final userMap = json['user'] is Map<String, dynamic> ? json['user'] as Map<String, dynamic> : json;

    return UserSession(
      id: userMap['id']?.toString() ?? userMap['_id']?.toString() ?? '',
      name: userMap['name']?.toString() ??
          userMap['fullName']?.toString() ??
          userMap['profile']?['name']?.toString() ??
          'User',
      phone: userMap['phone']?.toString() ?? userMap['phoneNumber']?.toString() ?? '',
      email: userMap['email']?.toString(),
      role: UserRole.fromString(userMap['role']?.toString()),
      kycStatus: userMap['kycStatus']?.toString() ??
          (userMap['isKycVerified'] == true ? 'VERIFIED' : 'NOT_STARTED'),
      kycRejectionReason: userMap['kycRejectionReason']?.toString(),
      walletBalance: (userMap['walletBalance'] as num?)?.toDouble() ??
          (userMap['wallet']?['balance'] as num?)?.toDouble() ??
          0.0,
      isHostApproved: userMap['isHostApproved'] == true || userMap['status'] == 'APPROVED',
      emergencyContact: userMap['emergencyPhone']?.toString() ??
          userMap['emergencyContact']?.toString() ??
          userMap['customerProfile']?['emergencyPhone']?.toString(),
      licenseNumber: userMap['licenseNumber']?.toString() ??
          userMap['customerProfile']?['licenseNumber']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'role': role.toServerString(),
      'kycStatus': kycStatus,
      'kycRejectionReason': kycRejectionReason,
      'walletBalance': walletBalance,
      'isHostApproved': isHostApproved,
      'emergencyContact': emergencyContact,
      'licenseNumber': licenseNumber,
    };
  }

  UserSession copyWith({
    String? name,
    String? phone,
    String? email,
    UserRole? role,
    String? kycStatus,
    String? kycRejectionReason,
    double? walletBalance,
    bool? isHostApproved,
    String? emergencyContact,
    String? licenseNumber,
  }) {
    return UserSession(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      role: role ?? this.role,
      kycStatus: kycStatus ?? this.kycStatus,
      kycRejectionReason: kycRejectionReason ?? this.kycRejectionReason,
      walletBalance: walletBalance ?? this.walletBalance,
      isHostApproved: isHostApproved ?? this.isHostApproved,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      licenseNumber: licenseNumber ?? this.licenseNumber,
    );
  }
}
