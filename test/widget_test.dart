import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:country_drive/core/storage/app_preferences_service.dart';
import 'package:country_drive/features/shared/auth/presentation/auth_controller.dart';
import 'package:country_drive/main.dart';

void main() {
  testWidgets('Phase 0 app smoke test - launches Splash and initializes Riverpod', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await AppPreferencesService.init();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesProvider.overrideWithValue(prefs),
        ],
        child: const CountryDriveApp(),
      ),
    );

    // Initial frame renders splash screen
    expect(find.text('CountryDrive', findRichText: true), findsOneWidget);
    expect(find.text('SELF-DRIVE RENTAL MARKETPLACE'), findsOneWidget);
  });
}
