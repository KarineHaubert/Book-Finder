import 'package:flutter/material.dart';
import 'package:book_finder/data/datasources/local/settings_local_data_source.dart';

class SettingsViewModel extends ChangeNotifier {
  final SettingsLocalDataSource _settingsLocalDataSource;

  SettingsViewModel(this._settingsLocalDataSource) {
    _loadSettings();
  }

  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  bool get isDarkMode => _themeMode == ThemeMode.dark;

  Future<void> _loadThemeMode() async {
    _themeMode = await _settingsLocalDataSource.getThemeMode();
    notifyListeners();
  }

  Future<void> updateThemeMode(ThemeMode? newThemeMode) async {
    if (newThemeMode == null || newThemeMode == _themeMode) return;

    _themeMode = newThemeMode;
    notifyListeners();

    await _settingsLocalDataSource.saveThemeMode(newThemeMode);
  }

  String? _languageCode;
  String? get languageCode => _languageCode;
  
  Future<void> _loadLanguage() async {
    _languageCode = await _settingsLocalDataSource.getLanguage();
    notifyListeners();
  }

  Future<void> updateLanguage(String newLanguageCode) async {
    if (newLanguageCode == _languageCode) return;

    _languageCode = newLanguageCode;
    notifyListeners();

    await _settingsLocalDataSource.saveLanguage(newLanguageCode);
   
  }

  Future<void> _loadSettings() async {
    await _loadThemeMode();
    await _loadLanguage();
  }
}