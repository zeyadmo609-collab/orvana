import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  static const _themeKey = 'is_dark_mode';
  static const _cityKey = 'selected_city';

  bool _isDarkMode = false;
  String _selectedCity = 'القاهرة';

  bool get isDarkMode => _isDarkMode;
  String get selectedCity => _selectedCity;

  ThemeProvider() {
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool(_themeKey) ?? false;
    _selectedCity = prefs.getString(_cityKey) ?? 'القاهرة';
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, _isDarkMode);
  }

  Future<void> setCity(String city) async {
    _selectedCity = city;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cityKey, city);
  }
}