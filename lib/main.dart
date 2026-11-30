
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:country_drive/core/config/env_config.dart';
import 'package:country_drive/core/router/app_router.dart';
import 'package:country_drive/core/storage/app_preferences_service.dart';
import 'package:country_drive/core/theme/app_theme.dart';
import 'package:country_drive/core/utils/toast_service.dart';
import 'package:country_drive/features/shared/auth/presentation/auth_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Initialize environment configuration & variables
  await EnvConfig.init();

  // 2. Initialize SharedPreferences service
  final prefsService = await AppPreferencesService.init();

  runApp(
    ProviderScope(
      overrides: [
        preferencesProvider.overrideWithValue(prefsService),
      ],
      child: const CountryDriveApp(),
    ),
  );
}

class CountryDriveApp extends ConsumerWidget {
  const CountryDriveApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'CountryDrive',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      scaffoldMessengerKey: ToastService.messengerKey,
      routerConfig: router,
    );
  }
}
