import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:country_drive/core/config/env_config.dart';
import 'package:country_drive/core/models/user_role.dart';
import 'package:country_drive/core/models/user_session.dart';
import 'package:country_drive/core/network/dio_client.dart';
import 'package:country_drive/core/storage/app_preferences_service.dart';
import 'package:country_drive/core/storage/secure_storage_service.dart';
import 'package:country_drive/features/shared/auth/data/mock_auth_repository.dart';
import 'package:country_drive/features/shared/auth/data/remote_auth_repository.dart';
import 'package:country_drive/features/shared/auth/domain/auth_repository.dart';

// Storage Providers
final preferencesProvider = Provider<AppPreferencesService>((ref) {
  throw UnimplementedError('Initialize preferencesProvider in main');
});

// Repository Provider (Supports Mock / Remote toggle via EnvConfig)
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final storage = ref.watch(secureStorageProvider);
  if (EnvConfig.useMockRepositories) {
    return MockAuthRepository(storage);
  }
  final client = ref.watch(dioClientProvider);
  return RemoteAuthRepository(client, storage);
});

// Auth State (AsyncNotifier)
class AuthController extends AsyncNotifier<UserSession?> {
  @override
  Future<UserSession?> build() async {
    return _restore();
  }

  Future<UserSession?> _restore() async {
    final repo = ref.read(authRepositoryProvider);
    try {
      final user = await repo.restoreSession();
      return user;
    } catch (_) {
      return null;
    }
  }

  Future<void> login({
    required String phone,
    required String password,
    required UserRole expectedRole,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(authRepositoryProvider);
      return await repo.login(phone: phone, password: password, expectedRole: expectedRole);
    });
  }

  Future<void> register({
    required String name,
    required String phone,
    required String password,
    required UserRole role,
    String? email,
    String? otp,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(authRepositoryProvider);
      return await repo.register(
        name: name,
        phone: phone,
        password: password,
        role: role,
        email: email,
        otp: otp,
      );
    });
  }

  Future<void> logout() async {
    state = const AsyncValue.loading();
    final repo = ref.read(authRepositoryProvider);
    await repo.logout();
    state = const AsyncValue.data(null);
  }

  void updateProfile({String? name, String? phone, String? email}) {
    final current = state.value;
    if (current != null) {
      state = AsyncValue.data(current.copyWith(
        name: name ?? current.name,
        phone: phone ?? current.phone,
        email: email ?? current.email,
      ));
    }
  }
}

final authControllerProvider = AsyncNotifierProvider<AuthController, UserSession?>(() {
  return AuthController();
});
