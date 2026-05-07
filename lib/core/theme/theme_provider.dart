// lib/core/theme/theme_provider.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_theme.dart';

class ThemeProvider extends ChangeNotifier {
  AppThemeMode _currentMode = AppThemeMode.midnight; // DEFAULT: Midnight Galaxy
  AppTheme _currentTheme = AppTheme.midnight;
  bool _isInitialized = false;

  AppThemeMode get currentMode => _currentMode;
  AppTheme get currentTheme => _currentTheme;
  bool get isInitialized => _isInitialized;

  ThemeProvider() {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Check if user has saved a theme preference
      final savedThemeName = prefs.getString('theme_mode');

      if (savedThemeName != null) {
        // User has a saved preference - load it
        try {
          _currentMode = AppThemeMode.values.firstWhere(
                (mode) => mode.name == savedThemeName,
            orElse: () => AppThemeMode.midnight,
          );
        } catch (e) {
          // If parsing fails, default to midnight
          _currentMode = AppThemeMode.midnight;
        }
      } else {
        // New user or reinstalled app - use Midnight Galaxy as default
        _currentMode = AppThemeMode.midnight;
        // Save the default theme
        await prefs.setString('theme_mode', AppThemeMode.midnight.name);
      }

      _currentTheme = AppTheme.fromMode(_currentMode);
      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      // If any error occurs, fallback to midnight theme
      _currentMode = AppThemeMode.midnight;
      _currentTheme = AppTheme.midnight;
      _isInitialized = true;
      notifyListeners();
    }
  }

  Future<void> setTheme(AppThemeMode mode) async {
    _currentMode = mode;
    _currentTheme = AppTheme.fromMode(mode);

    // Save theme preference using the enum name
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme_mode', mode.name);

    notifyListeners();
  }

  // Helper methods for easy access to theme properties
  LinearGradient get backgroundGradient => LinearGradient(
    colors: _currentTheme.backgroundGradient,
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  LinearGradient get cardGradient => LinearGradient(
    colors: _currentTheme.cardGradient,
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  LinearGradient get accentGradient => LinearGradient(
    colors: _currentTheme.accentGradient,
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  LinearGradient get buttonGradient => LinearGradient(
    colors: _currentTheme.buttonGradient,
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  BoxDecoration get backgroundDecoration => BoxDecoration(
    gradient: backgroundGradient,
  );

  BoxDecoration cardDecoration({double radius = 18}) => BoxDecoration(
    borderRadius: BorderRadius.circular(radius),
    gradient: cardGradient,
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.35),
        blurRadius: 10,
        offset: const Offset(0, 5),
      ),
    ],
  );

  // Method to reset to default theme
  Future<void> resetToDefault() async {
    await setTheme(AppThemeMode.midnight);
  }
}