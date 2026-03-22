import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../data/services/storage_service.dart';
import '../core/values/app_colors.dart';
import '../core/theme/app_theme.dart';

/// Global Theme Controller - Manages app theme and colors dynamically
class ThemeController extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();

  // Observable theme mode
  final Rx<ThemeMode> themeMode = ThemeMode.light.obs;

  // Observable colors
  final Rx<Color> primaryColor = AppColors.primary.obs;
  final Rx<Color> secondaryColor = AppColors.secondary.obs;

  @override
  void onInit() {
    super.onInit();
    _loadThemePreferences();
  }

  /// Load theme preferences from storage
  void _loadThemePreferences() {
    // Load theme mode
    final savedThemeMode = _storageService.getThemeMode();
    themeMode.value = savedThemeMode == 'dark'
        ? ThemeMode.dark
        : ThemeMode.light;

    // Load primary color
    final savedPrimaryColor = _storageService.getInt('primary_color');
    if (savedPrimaryColor != 0) {
      primaryColor.value = Color(savedPrimaryColor);
    }

    // Load secondary color
    final savedSecondaryColor = _storageService.getInt('secondary_color');
    if (savedSecondaryColor != 0) {
      secondaryColor.value = Color(savedSecondaryColor);
    }
  }

  /// Check if dark mode is active
  bool get isDarkMode => themeMode.value == ThemeMode.dark;

  /// Get background color based on theme
  Color get backgroundColor {
    return isDarkMode ? AppColors.backgroundDark : AppColors.background;
  }

  /// Get surface color based on theme
  Color get surfaceColor {
    return isDarkMode ? AppColors.surfaceDark : AppColors.surface;
  }

  /// Get text primary color based on theme
  Color get textPrimaryColor {
    return isDarkMode ? AppColors.textPrimaryDark : AppColors.textPrimary;
  }

  /// Get text secondary color based on theme
  Color get textSecondaryColor {
    return isDarkMode ? AppColors.textSecondaryDark : AppColors.textSecondary;
  }

  /// Get border color based on theme
  Color get borderColor {
    return isDarkMode ? AppColors.borderDark : AppColors.border;
  }

  /// Get primary gradient
  LinearGradient get primaryGradient {
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [primaryColor.value, primaryColor.value.withValues(alpha: 0.8)],
    );
  }

  /// Get secondary gradient
  LinearGradient get secondaryGradient {
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        secondaryColor.value,
        secondaryColor.value.withValues(alpha: 0.8),
      ],
    );
  }

  /// Toggle dark mode
  Future<void> toggleDarkMode() async {
    themeMode.value = isDarkMode ? ThemeMode.light : ThemeMode.dark;
    await _storageService.saveThemeMode(isDarkMode ? 'dark' : 'light');
    Get.changeThemeMode(themeMode.value);
  }

  /// Update primary color
  Future<void> updatePrimaryColor(Color color) async {
    primaryColor.value = color;
    await _storageService.saveInt('primary_color', color.toARGB32());
  }

  /// Update secondary color
  Future<void> updateSecondaryColor(Color color) async {
    secondaryColor.value = color;
    await _storageService.saveInt('secondary_color', color.toARGB32());
  }

  /// Generate dynamic theme based on saved colors
  ThemeData generateLightTheme() {
    final baseTheme = AppTheme.lightTheme;
    return baseTheme.copyWith(
      primaryColor: primaryColor.value,
      colorScheme: baseTheme.colorScheme.copyWith(
        primary: primaryColor.value,
        secondary: secondaryColor.value,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primaryColor.value,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor.value,
          foregroundColor: Colors.white,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: primaryColor.value,
      ),
    );
  }

  /// Generate dynamic dark theme based on saved colors
  ThemeData generateDarkTheme() {
    final baseTheme = AppTheme.darkTheme;
    return baseTheme.copyWith(
      primaryColor: primaryColor.value,
      colorScheme: baseTheme.colorScheme.copyWith(
        primary: primaryColor.value,
        secondary: secondaryColor.value,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primaryColor.value,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor.value,
          foregroundColor: Colors.white,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: primaryColor.value,
      ),
    );
  }
}
