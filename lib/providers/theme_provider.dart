import 'package:flutter/material.dart';

/// State management for the application theme mode.
///
/// Persists the user's preference between light, dark, and system themes.
class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;

  /// The current theme mode.
  ThemeMode get themeMode => _themeMode;

  /// Whether dark mode is currently active.
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  /// Sets the theme mode to a specific value.
  void setThemeMode(ThemeMode mode) {
    if (_themeMode != mode) {
      _themeMode = mode;
      notifyListeners();
    }
  }

  /// Toggles between light and dark mode.
  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }
}
