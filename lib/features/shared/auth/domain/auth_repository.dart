import 'package:country_drive/core/models/user_role.dart';
import 'package:country_drive/core/models/user_session.dart';

abstract class AuthRepository {
  Future<UserSession> restoreSession();

  Future<UserSession> login({
    required String phone,
    required String password,
    required UserRole expectedRole,
  });

  Future<void> sendOtp({
    required String phone,
    String purpose = 'REGISTER',
    UserRole? role,
  });

  Future<bool> verifyOtp({
    required String phone,
    required String otp,
  });

  Future<UserSession> register({
    required String name,
    required String phone,
    required String password,
    required UserRole role,
    String? email,
    String? otp,
  });

  Future<void> forgotPassword({required String phone});

  Future<void> resetPassword({
    required String phone,
    required String otp,
    required String newPassword,
  });

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  });

  Future<UserSession> getMe();

  Future<UserSession> updateProfile(Map<String, dynamic> data);

  Future<void> logout();
}
