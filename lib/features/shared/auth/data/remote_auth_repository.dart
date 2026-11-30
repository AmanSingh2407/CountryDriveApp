import 'package:country_drive/core/models/api_response.dart';
import 'package:country_drive/core/models/user_role.dart';
import 'package:country_drive/core/models/user_session.dart';
import 'package:country_drive/core/network/api_endpoints.dart';
import 'package:country_drive/core/network/api_exceptions.dart';
import 'package:country_drive/core/network/dio_client.dart';
import 'package:country_drive/core/storage/secure_storage_service.dart';
import 'package:country_drive/features/shared/auth/domain/auth_repository.dart';

class RemoteAuthRepository implements AuthRepository {
  final DioClient _client;
  final SecureStorageService _storage;

  RemoteAuthRepository(this._client, this._storage);

  @override
  Future<UserSession> restoreSession() async {
    final token = await _storage.getAccessToken();
    if (token == null || token.isEmpty) {
      throw UnauthorizedException();
    }
    return getMe();
  }

  @override
  Future<UserSession> login({
    required String phone,
    required String password,
    required UserRole expectedRole,
  }) async {
    try {
      final res = await _client.dio.post(
        ApiEndpoints.login,
        data: {
          'phone': phone,
          'password': password,
        },
      );

      final apiResponse = ApiResponse.fromJson(
        res.data as Map<String, dynamic>,
        (data) => UserSession.fromJson(data as Map<String, dynamic>),
      );

      if (apiResponse.data == null) {
        throw ApiException(message: apiResponse.message ?? 'Login failed');
      }

      final user = apiResponse.data!;

      // Enforce role gating as instructed:
      // "Login rejects the wrong role with a clear message (e.g. customer account trying to enter Vendor panel)"
      if (user.role != expectedRole) {
        final requiredRoleName = expectedRole == UserRole.host ? 'a host' : 'a customer';
        throw ForbiddenException(
          message: 'This account is not $requiredRoleName account. Please select the appropriate portal.',
        );
      }

      // Save token defensively extracted from response
      final rawMap = res.data as Map<String, dynamic>;
      final token = rawMap['token']?.toString() ??
          rawMap['accessToken']?.toString() ??
          rawMap['data']?['token']?.toString();
      final refreshToken = rawMap['refreshToken']?.toString() ??
          rawMap['data']?['refreshToken']?.toString();

      if (token != null) {
        await _storage.saveTokens(accessToken: token, refreshToken: refreshToken);
        await _storage.saveUserRole(user.role.toServerString());
      }

      return user;
    } catch (e) {
      throw _client.parseError(e);
    }
  }

  @override
  Future<void> sendOtp({
    required String phone,
    String purpose = 'REGISTER',
    UserRole? role,
  }) async {
    try {
      await _client.dio.post(
        ApiEndpoints.sendOtp,
        data: {'phone': phone, 'purpose': purpose, if (role != null) 'role': role.toServerString()},
      );
    } catch (e) {
      throw _client.parseError(e);
    }
  }

  @override
  Future<bool> verifyOtp({required String phone, required String otp}) async {
    try {
      final res = await _client.dio.post(
        ApiEndpoints.verifyOtp,
        data: {'phone': phone, 'otp': otp},
      );
      final json = res.data as Map<String, dynamic>;
      return json['verified'] == true || json['success'] == true;
    } catch (e) {
      throw _client.parseError(e);
    }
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
    try {
      final res = await _client.dio.post(
        ApiEndpoints.register,
        data: {
          'name': name,
          'phone': phone,
          'password': password,
          'role': role.toServerString(),
          if (email != null && email.isNotEmpty) 'email': email,
          if (otp != null && otp.isNotEmpty) 'otp': otp,
        },
      );

      final apiResponse = ApiResponse.fromJson(
        res.data as Map<String, dynamic>,
        (data) => UserSession.fromJson(data as Map<String, dynamic>),
      );

      if (apiResponse.data == null) {
        throw ApiException(message: apiResponse.message ?? 'Registration failed');
      }

      final rawMap = res.data as Map<String, dynamic>;
      final token = rawMap['token']?.toString() ??
          rawMap['accessToken']?.toString() ??
          rawMap['data']?['token']?.toString();
      final refreshToken = rawMap['refreshToken']?.toString() ??
          rawMap['data']?['refreshToken']?.toString();

      if (token != null) {
        await _storage.saveTokens(accessToken: token, refreshToken: refreshToken);
        await _storage.saveUserRole(apiResponse.data!.role.toServerString());
      }

      return apiResponse.data!;
    } catch (e) {
      throw _client.parseError(e);
    }
  }

  @override
  Future<void> forgotPassword({required String phone}) async {
    try {
      await _client.dio.post(
        ApiEndpoints.forgotPassword,
        data: {'phone': phone},
      );
    } catch (e) {
      throw _client.parseError(e);
    }
  }

  @override
  Future<void> resetPassword({
    required String phone,
    required String otp,
    required String newPassword,
  }) async {
    try {
      await _client.dio.post(
        ApiEndpoints.resetPassword,
        data: {
          'phone': phone,
          'otp': otp,
          'newPassword': newPassword,
        },
      );
    } catch (e) {
      throw _client.parseError(e);
    }
  }

  @override
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      await _client.dio.post(
        ApiEndpoints.changePassword,
        data: {
          'oldPassword': oldPassword,
          'newPassword': newPassword,
        },
      );
    } catch (e) {
      throw _client.parseError(e);
    }
  }

  @override
  Future<UserSession> getMe() async {
    try {
      final res = await _client.dio.get(ApiEndpoints.me);
      final apiResponse = ApiResponse.fromJson(
        res.data as Map<String, dynamic>,
        (data) => UserSession.fromJson(data as Map<String, dynamic>),
      );
      if (apiResponse.data == null) {
        throw ApiException(message: 'Failed to retrieve user profile');
      }
      return apiResponse.data!;
    } catch (e) {
      throw _client.parseError(e);
    }
  }

  @override
  Future<UserSession> updateProfile(Map<String, dynamic> data) async {
    try {
      final res = await _client.dio.patch(ApiEndpoints.me, data: data);
      final apiResponse = ApiResponse.fromJson(
        res.data as Map<String, dynamic>,
        (data) => UserSession.fromJson(data as Map<String, dynamic>),
      );
      if (apiResponse.data == null) {
        throw ApiException(message: 'Failed to update user profile');
      }
      return apiResponse.data!;
    } catch (e) {
      throw _client.parseError(e);
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _client.dio.post(ApiEndpoints.logout);
    } catch (_) {
      // Ignore network failures on logout; local token clearance is primary
    } finally {
      await _storage.clearSession();
    }
  }
}
