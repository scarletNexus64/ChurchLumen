import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/theme_controller.dart';
import '../../../data/services/storage_service.dart';
import '../../../routes/app_routes.dart';

class ThemeSelectionController extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();

  // Theme modes
  final RxBool isDarkMode = false.obs;

  // Available primary colors
  final List<ThemeColorOption> primaryColors = [
    ThemeColorOption(
      name: 'Indigo',
      color: const Color(0xFF6366F1),
      lightColor: const Color(0xFF818CF8),
    ),
    ThemeColorOption(
      name: 'Purple',
      color: const Color(0xFF8B5CF6),
      lightColor: const Color(0xFFA78BFA),
    ),
    ThemeColorOption(
      name: 'Blue',
      color: const Color(0xFF3B82F6),
      lightColor: const Color(0xFF60A5FA),
    ),
    ThemeColorOption(
      name: 'Emerald',
      color: const Color(0xFF10B981),
      lightColor: const Color(0xFF34D399),
    ),
    ThemeColorOption(
      name: 'Rose',
      color: const Color(0xFFEC4899),
      lightColor: const Color(0xFFF472B6),
    ),
    ThemeColorOption(
      name: 'Orange',
      color: const Color(0xFFF97316),
      lightColor: const Color(0xFFFB923C),
    ),
  ];

  // Available secondary colors
  final List<ThemeColorOption> secondaryColors = [
    ThemeColorOption(
      name: 'Emerald',
      color: const Color(0xFF10B981),
      lightColor: const Color(0xFF34D399),
    ),
    ThemeColorOption(
      name: 'Amber',
      color: const Color(0xFFF59E0B),
      lightColor: const Color(0xFFFBBF24),
    ),
    ThemeColorOption(
      name: 'Teal',
      color: const Color(0xFF14B8A6),
      lightColor: const Color(0xFF2DD4BF),
    ),
    ThemeColorOption(
      name: 'Pink',
      color: const Color(0xFFEC4899),
      lightColor: const Color(0xFFF472B6),
    ),
    ThemeColorOption(
      name: 'Cyan',
      color: const Color(0xFF06B6D4),
      lightColor: const Color(0xFF22D3EE),
    ),
    ThemeColorOption(
      name: 'Violet',
      color: const Color(0xFF8B5CF6),
      lightColor: const Color(0xFFA78BFA),
    ),
  ];

  // Selected colors
  final Rx<ThemeColorOption> selectedPrimaryColor = ThemeColorOption(
    name: 'Indigo',
    color: const Color(0xFF6366F1),
    lightColor: const Color(0xFF818CF8),
  ).obs;

  final Rx<ThemeColorOption> selectedSecondaryColor = ThemeColorOption(
    name: 'Emerald',
    color: const Color(0xFF10B981),
    lightColor: const Color(0xFF34D399),
  ).obs;

  @override
  void onInit() {
    super.onInit();
    _loadSavedTheme();
  }

  /// Load saved theme preferences
  void _loadSavedTheme() {
    final themeMode = _storageService.getThemeMode();
    isDarkMode.value = themeMode == 'dark';

    // Load saved colors if any
    final savedPrimaryColorName = _storageService.getString(
      'primary_color_name',
    );
    if (savedPrimaryColorName != null) {
      final colorOption = primaryColors.firstWhereOrNull(
        (c) => c.name == savedPrimaryColorName,
      );
      if (colorOption != null) {
        selectedPrimaryColor.value = colorOption;
      }
    }

    final savedSecondaryColorName = _storageService.getString(
      'secondary_color_name',
    );
    if (savedSecondaryColorName != null) {
      final colorOption = secondaryColors.firstWhereOrNull(
        (c) => c.name == savedSecondaryColorName,
      );
      if (colorOption != null) {
        selectedSecondaryColor.value = colorOption;
      }
    }
  }

  /// Toggle dark mode
  void toggleDarkMode() {
    isDarkMode.value = !isDarkMode.value;
  }

  /// Select primary color
  void selectPrimaryColor(ThemeColorOption color) {
    selectedPrimaryColor.value = color;
  }

  /// Select secondary color
  void selectSecondaryColor(ThemeColorOption color) {
    selectedSecondaryColor.value = color;
  }

  /// Save theme and continue
  Future<void> saveAndContinue() async {
    // Save theme mode
    await _storageService.saveThemeMode(isDarkMode.value ? 'dark' : 'light');

    // Save color preferences
    await _storageService.saveString(
      'primary_color_name',
      selectedPrimaryColor.value.name,
    );
    await _storageService.saveString(
      'secondary_color_name',
      selectedSecondaryColor.value.name,
    );

    // Save primary color value
    await _storageService.saveInt(
      'primary_color',
      selectedPrimaryColor.value.color.toARGB32(),
    );
    await _storageService.saveInt(
      'secondary_color',
      selectedSecondaryColor.value.color.toARGB32(),
    );

    // Mark theme selection as completed
    await _storageService.saveBool('has_selected_theme', true);

    // Update global theme controller
    try {
      final themeController = Get.find<ThemeController>();
      await themeController.updatePrimaryColor(
        selectedPrimaryColor.value.color,
      );
      await themeController.updateSecondaryColor(
        selectedSecondaryColor.value.color,
      );
      if (isDarkMode.value != themeController.isDarkMode) {
        await themeController.toggleDarkMode();
      }
    } catch (e) {
      // Theme controller might not be initialized yet
      debugPrint('Theme controller not found: $e');
    }

    // Navigate to pricing plans (Step 3)
    Get.toNamed(AppRoutes.pricingPlans);
  }
}

class ThemeColorOption {
  final String name;
  final Color color;
  final Color lightColor;

  ThemeColorOption({
    required this.name,
    required this.color,
    required this.lightColor,
  });
}
