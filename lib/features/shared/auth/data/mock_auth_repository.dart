import 'package:country_drive/core/models/user_role.dart';
import 'package:country_drive/core/models/user_session.dart';
import 'package:country_drive/core/network/api_exceptions.dart';
import 'package:country_drive/core/storage/secure_storage_service.dart';
import 'package:country_drive/features/shared/auth/domain/auth_repository.dart';

class MockAuthRepository implements AuthRepository {
  final SecureStorageService _storage;

  static UserSession customerUser = const UserSession(
    id: 'usr_mock_001',
    name: 'Aditya Deshmukh',
    phone: '+91 98200 45123',
    email: 'aditya.deshmukh@gmail.com',
    role: UserRole.customer,
    kycStatus: 'VERIFIED',
    walletBalance: 1500.0,
    licenseNumber: 'KA-01-2022-0045891',
    emergencyContact: '+91 98200 11223',
  );

  static UserSession hostUser = const UserSession(
    id: 'host_mock_002',
    name: 'Rajesh Kumar Sharma',
    phone: '+91 98111 88442',
    email: 'rajesh.host@countrydrive.in',
    role: UserRole.host,
    kycStatus: 'VERIFIED',
    isHostApproved: true,
    walletBalance: 14200.0,
  );

  UserSession? _currentUser;

  MockAuthRepository(this._storage);

  @override
  Future<UserSession> restoreSession() async {
    final token = await _storage.getAccessToken();
    if (token == null) throw UnauthorizedException();
    final roleStr = await _storage.getUserRole();
    final role = UserRole.fromString(roleStr);
    _currentUser = role == UserRole.host ? hostUser : customerUser;
    return _currentUser!;
  }

  @override
  Future<UserSession> login({
    required String phone,
    required String password,
    required UserRole expectedRole,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));

    // Role check simulation
    if (phone.contains('host') || expectedRole == UserRole.host) {
      if (expectedRole == UserRole.customer && phone == '+91 98111 88442') {
        throw ForbiddenException(message: 'This account is a host account. Please select Host Panel.');
      }
      _currentUser = hostUser;
    } else {
      if (expectedRole == UserRole.host && phone == '+91 98200 45123') {
        throw ForbiddenException(message: 'This account is not a host account. Please select Customer Panel.');
      }
      _currentUser = customerUser;
    }

    await _storage.saveTokens(accessToken: 'mock_jwt_token_${_currentUser!.id}');
    await _storage.saveUserRole(_currentUser!.role.toServerString());
    return _currentUser!;
  }

  @override
  Future<void> sendOtp({
    required String phone,
    String purpose = 'REGISTER',
    UserRole? role,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
  }

  @override
  Future<bool> verifyOtp({required String phone, required String otp}) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return otp == '123456';
  }

  @override
  Future<UserSession> register({
    required String name,
    required String phone,
    required String password,
    required UserRole role,
    String? email,
    String? otp,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));
    _currentUser = UserSession(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      phone: phone,
      email: email,
      role: role,
      kycStatus: 'NOT_STARTED',
    );
    await _storage.saveTokens(accessToken: 'mock_jwt_token_${_currentUser!.id}');
    await _storage.saveUserRole(role.toServerString());
    return _currentUser!;
  }

  @override
  Future<void> forgotPassword({required String phone}) async {
    await Future.delayed(const Duration(milliseconds: 300));
  }

  @override
  Future<void> resetPassword({
    required String phone,
    required String otp,
    required String newPassword,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));
  }

  @override
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));
  }

  @override
  Future<UserSession> getMe() async {
    return _currentUser ?? customerUser;
  }

  @override
  Future<UserSession> updateProfile(Map<String, dynamic> data) async {
    _currentUser = _currentUser?.copyWith(
          name: data['name']?.toString(),
          email: data['email']?.toString(),
          emergencyContact: data['emergencyPhone']?.toString(),
        ) ??
        customerUser;
    return _currentUser!;
  }

  @override
  Future<void> logout() async {
    _currentUser = null;
    await _storage.clearSession();
  }
}
