import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class SettingsLocalDataSource {
  Future<void> saveThemeMode(ThemeMode themeMode);
  Future<ThemeMode> getThemeMode();

  Future<void> saveLanguage(String languageCode);
  Future<String?> getLanguage();
}


const String _themeModeKey = 'app_theme_mode';
const String _languageCodeKey = 'app_language_code';

class SettingsLocalDataSourceImpl implements SettingsLocalDataSource {
  final SharedPreferences _sharedPreferences;

  SettingsLocalDataSourceImpl(this._sharedPreferences);

  @override
  Future<ThemeMode> getThemeMode() async {
    final themeString = _sharedPreferences.getString(_themeModeKey);
    if (themeString == ThemeMode.dark.toString()) {
      return ThemeMode.dark;
    } else if (themeString == ThemeMode.light.toString()) {
      return ThemeMode.light;
    }
    return ThemeMode.system;
  }

  @override
  Future<void> saveThemeMode(ThemeMode themeMode) async {
    await _sharedPreferences.setString(_themeModeKey, themeMode.toString());
  }

  @override
  Future<String?> getLanguage() async {
    return _sharedPreferences.getString(_languageCodeKey);
  }

  @override
  Future<void> saveLanguage(String languageCode) async {
    await _sharedPreferences.setString(_languageCodeKey, languageCode);
  }
}