import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/values/app_values.dart';
import '../controllers/theme_selection_controller.dart';

class ThemeSelectionView extends GetView<ThemeSelectionController> {
  const ThemeSelectionView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isDark = controller.isDarkMode.value;
      final bgColor = isDark
          ? const Color(0xFF111827)
          : const Color(0xFFF9FAFB);
      final cardColor = isDark ? const Color(0xFF1F2937) : Colors.white;
      final textColor = isDark
          ? const Color(0xFFF9FAFB)
          : const Color(0xFF111827);
      final subtextColor = isDark
          ? const Color(0xFF9CA3AF)
          : const Color(0xFF6B7280);

      return Scaffold(
        backgroundColor: bgColor,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),

                // Header
                _buildHeader(textColor, subtextColor),

                const SizedBox(height: 40),

                // Content
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Dark Mode Toggle
                        _buildDarkModeToggle(
                          cardColor,
                          textColor,
                          subtextColor,
                        ),

                        const SizedBox(height: 32),

                        // Primary Color Selection
                        _buildColorSection(
                          title: 'Couleur principale',
                          subtitle: 'Choisissez votre couleur préférée',
                          colors: controller.primaryColors,
                          selectedColor: controller.selectedPrimaryColor.value,
                          onSelect: controller.selectPrimaryColor,
                          textColor: textColor,
                          subtextColor: subtextColor,
                        ),

                        const SizedBox(height: 32),

                        // Secondary Color Selection
                        _buildColorSection(
                          title: 'Couleur secondaire',
                          subtitle: 'Pour les accents et détails',
                          colors: controller.secondaryColors,
                          selectedColor:
                              controller.selectedSecondaryColor.value,
                          onSelect: controller.selectSecondaryColor,
                          textColor: textColor,
                          subtextColor: subtextColor,
                        ),

                        const SizedBox(height: 32),

                        // Preview
                        _buildPreview(cardColor, textColor, subtextColor),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Continue Button
                _buildContinueButton(),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildHeader(Color textColor, Color subtextColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Personnalisez votre expérience',
          style: GoogleFonts.inter(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: textColor,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Choisissez les couleurs et le thème qui vous conviennent',
          style: GoogleFonts.inter(
            fontSize: 15,
            color: subtextColor,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildDarkModeToggle(
    Color cardColor,
    Color textColor,
    Color subtextColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(AppValues.radiusMedium),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: controller.isDarkMode.value
                  ? controller.selectedPrimaryColor.value.color.withValues(
                      alpha: 0.1,
                    )
                  : controller.selectedPrimaryColor.value.color.withValues(
                      alpha: 0.1,
                    ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              controller.isDarkMode.value ? Icons.dark_mode : Icons.light_mode,
              color: controller.selectedPrimaryColor.value.color,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.isDarkMode.value ? 'Mode sombre' : 'Mode clair',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Basculer entre clair et sombre',
                  style: GoogleFonts.inter(fontSize: 13, color: subtextColor),
                ),
              ],
            ),
          ),
          Switch(
            value: controller.isDarkMode.value,
            onChanged: (_) => controller.toggleDarkMode(),
            activeThumbColor: controller.selectedPrimaryColor.value.color,
          ),
        ],
      ),
    );
  }

  Widget _buildColorSection({
    required String title,
    required String subtitle,
    required List colors,
    required selectedColor,
    required Function onSelect,
    required Color textColor,
    required Color subtextColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: GoogleFonts.inter(fontSize: 13, color: subtextColor),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: colors.map((color) {
            final isSelected = selectedColor.name == color.name;
            return GestureDetector(
              onTap: () => onSelect(color),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: isSelected ? 66 : 60,
                height: isSelected ? 66 : 60,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [color.color, color.lightColor],
                  ),
                  borderRadius: BorderRadius.circular(isSelected ? 18 : 16),
                  border: Border.all(
                    color: isSelected ? Colors.white : Colors.transparent,
                    width: isSelected ? 3 : 0,
                  ),
                  boxShadow: [
                    if (isSelected)
                      BoxShadow(
                        color: color.color.withValues(alpha: 0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                  ],
                ),
                child: isSelected
                    ? const Icon(Icons.check, color: Colors.white, size: 28)
                    : null,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildPreview(Color cardColor, Color textColor, Color subtextColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(AppValues.radiusMedium),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Aperçu',
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: controller.selectedPrimaryColor.value.color,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      'Principale',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: controller.selectedSecondaryColor.value.color,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      'Secondaire',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContinueButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: controller.saveAndContinue,
        style: ElevatedButton.styleFrom(
          backgroundColor: controller.selectedPrimaryColor.value.color,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppValues.radiusMedium),
          ),
        ),
        child: Text(
          'Continuer',
          style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
