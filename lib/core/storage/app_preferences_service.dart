import 'package:shared_preferences/shared_preferences.dart';
import 'package:country_drive/core/config/app_constants.dart';

class AppPreferencesService {
  final SharedPreferences _prefs;

  AppPreferencesService(this._prefs);

  static Future<AppPreferencesService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return AppPreferencesService(prefs);
  }

  bool get isOnboardingCompleted =>
      _prefs.getBool(AppConstants.keyOnboardingCompleted) ?? false;

  Future<void> setOnboardingCompleted(bool value) async {
    await _prefs.setBool(AppConstants.keyOnboardingCompleted, value);
  }

  String? get activePanel => _prefs.getString(AppConstants.keyActivePanel);

  Future<void> setActivePanel(String panel) async {
    await _prefs.setString(AppConstants.keyActivePanel, panel);
  }

  String get savedCity => _prefs.getString(AppConstants.keySavedCity) ?? 'Bengaluru';

  Future<void> setSavedCity(String city) async {
    await _prefs.setString(AppConstants.keySavedCity, city);
  }
}
