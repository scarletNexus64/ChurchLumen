import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:country_code_picker/country_code_picker.dart';
import '../../../controllers/theme_controller.dart';
import '../../../core/values/app_values.dart';
import '../controllers/church_discovery_controller.dart';

class ChurchDiscoveryView extends GetView<ChurchDiscoveryController> {
  const ChurchDiscoveryView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final primaryColor = themeController.primaryColor.value;
    final secondaryColor = themeController.secondaryColor.value;

    return Scaffold(
      backgroundColor: themeController.backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),

              // Back button
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => Get.back(),
                  icon: Icon(
                    Icons.arrow_back,
                    color: themeController.textPrimaryColor,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Illustration
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [primaryColor, secondaryColor],
                  ),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: primaryColor.withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.church_rounded,
                  size: 70,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 40),

              // Title
              Obx(
                () => Text(
                  controller.isRegistering.value
                      ? 'Créer un compte'
                      : 'Connexion',
                  style: GoogleFonts.inter(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: themeController.textPrimaryColor,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Subtitle
              Text(
                'Découvrez et rejoignez des églises près de chez vous',
                style: GoogleFonts.inter(
                  fontSize: 15,
                  color: themeController.textSecondaryColor,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 40),

              // Phone Number Label
              Text(
                'Numéro WhatsApp',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: themeController.textPrimaryColor,
                ),
              ),

              const SizedBox(height: 12),

              // Phone Input
              Container(
                decoration: BoxDecoration(
                  color: themeController.surfaceColor,
                  borderRadius: BorderRadius.circular(AppValues.radiusMedium),
                  border: Border.all(
                    color: themeController.borderColor,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    // Country Code Picker
                    CountryCodePicker(
                      onChanged: (country) {
                        controller.selectedCountryCode.value =
                            country.dialCode ?? '+1';
                      },
                      initialSelection: 'CM',
                      favorite: const ['+237', 'CM', '+243', 'CD'],
                      showCountryOnly: false,
                      showOnlyCountryWhenClosed: false,
                      alignLeft: false,
                      padding: EdgeInsets.zero,
                      textStyle: GoogleFonts.inter(
                        fontSize: 16,
                        color: themeController.textPrimaryColor,
                        fontWeight: FontWeight.w500,
                      ),
                      dialogTextStyle: GoogleFonts.inter(
                        fontSize: 14,
                        color: themeController.textPrimaryColor,
                      ),
                      searchDecoration: InputDecoration(
                        hintText: 'Rechercher un pays',
                        hintStyle: GoogleFonts.inter(
                          color: themeController.textSecondaryColor,
                        ),
                      ),
                      dialogBackgroundColor: themeController.surfaceColor,
                      barrierColor: Colors.black.withValues(alpha: 0.5),
                    ),

                    // Divider
                    Container(
                      width: 1,
                      height: 32,
                      color: themeController.borderColor,
                    ),

                    // Phone TextField
                    Expanded(
                      child: TextField(
                        controller: controller.phoneController,
                        keyboardType: TextInputType.phone,
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          color: themeController.textPrimaryColor,
                          fontWeight: FontWeight.w500,
                        ),
                        decoration: InputDecoration(
                          hintText: '812 345 678',
                          hintStyle: GoogleFonts.inter(
                            color: themeController.textSecondaryColor,
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Helper text
              Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 16,
                    color: themeController.textSecondaryColor,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Obx(
                      () => Text(
                        controller.isRegistering.value
                            ? 'Ce numéro sera utilisé pour vous authentifier'
                            : 'Entrez le numéro utilisé lors de l\'inscription',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: themeController.textSecondaryColor,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // Submit Button
              Obx(
                () => SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: controller.isLoading.value
                        ? null
                        : controller.sendOtp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppValues.radiusMedium,
                        ),
                      ),
                    ),
                    child: controller.isLoading.value
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                controller.isRegistering.value
                                    ? 'Créer mon compte'
                                    : 'Se connecter',
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.arrow_forward, size: 20),
                            ],
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Toggle Mode
              Obx(
                () => Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      controller.isRegistering.value
                          ? 'Vous avez déjà un compte ? '
                          : 'Pas encore de compte ? ',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: themeController.textSecondaryColor,
                      ),
                    ),
                    TextButton(
                      onPressed: controller.toggleMode,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        controller.isRegistering.value
                            ? 'Se connecter'
                            : 'Créer un compte',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // Features
              _buildFeature(
                icon: Icons.search,
                title: 'Découvrez des églises',
                description: 'Trouvez les églises autour de vous',
                themeController: themeController,
                color: primaryColor,
              ),

              const SizedBox(height: 16),

              _buildFeature(
                icon: Icons.groups,
                title: 'Rejoignez une communauté',
                description: 'Connectez-vous avec d\'autres croyants',
                themeController: themeController,
                color: secondaryColor,
              ),

              const SizedBox(height: 16),

              _buildFeature(
                icon: Icons.favorite,
                title: 'Soutenez votre église',
                description: 'Faites des dons et participez',
                themeController: themeController,
                color: const Color(0xFFF59E0B),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeature({
    required IconData icon,
    required String title,
    required String description,
    required ThemeController themeController,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: themeController.surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: themeController.borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: themeController.textPrimaryColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: themeController.textSecondaryColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
