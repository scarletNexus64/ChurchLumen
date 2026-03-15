import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:country_code_picker/country_code_picker.dart';
import '../../../controllers/theme_controller.dart';
import '../../../core/values/app_values.dart';
import '../controllers/auth_controller.dart';

class LoginView extends GetView<AuthController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final primaryColor = themeController.primaryColor.value;

    return Scaffold(
      backgroundColor: themeController.backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 40),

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

              // Logo
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(12),
                child: Image.asset(
                  'assets/images/logo.png',
                  fit: BoxFit.contain,
                ),
              ),

              const SizedBox(height: 32),

              // Title
              Text(
                'Connexion',
                style: GoogleFonts.inter(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: themeController.textPrimaryColor,
                ),
              ),

              const SizedBox(height: 12),

              // Subtitle
              Text(
                'Entrez votre numero WhatsApp et, si vous voulez, votre email pour recevoir un code de verification',
                style: GoogleFonts.inter(
                  fontSize: 15,
                  color: themeController.textSecondaryColor,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 40),

              // Phone Number Input
              Text(
                'Numéro de téléphone',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: themeController.textPrimaryColor,
                ),
              ),

              const SizedBox(height: 12),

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

                    // Phone Number TextField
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
                    child: Text(
                      'Nous enverrons le meme code OTP sur WhatsApp et par email si vous le renseignez',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: themeController.textSecondaryColor,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              Text(
                'Email (optionnel)',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: themeController.textPrimaryColor,
                ),
              ),

              const SizedBox(height: 12),

              Container(
                decoration: BoxDecoration(
                  color: themeController.surfaceColor,
                  borderRadius: BorderRadius.circular(AppValues.radiusMedium),
                  border: Border.all(
                    color: themeController.borderColor,
                    width: 1.5,
                  ),
                ),
                child: TextField(
                  controller: controller.emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    color: themeController.textPrimaryColor,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    hintText: 'vous@exemple.com',
                    hintStyle: GoogleFonts.inter(
                      color: themeController.textSecondaryColor,
                    ),
                    prefixIcon: Icon(
                      Icons.mail_outline,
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

              const SizedBox(height: 40),

              // Send OTP Button
              Obx(
                () => SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: controller.isLoading.value
                        ? null
                        : () => controller.sendOtp(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      disabledBackgroundColor: primaryColor.withValues(
                        alpha: 0.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppValues.radiusMedium,
                        ),
                      ),
                    ),
                    child: controller.isLoading.value
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Envoyer le code',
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

              // Terms and Privacy
              Text.rich(
                TextSpan(
                  text: 'En continuant, vous acceptez nos ',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: themeController.textSecondaryColor,
                  ),
                  children: [
                    TextSpan(
                      text: 'Conditions d\'utilisation',
                      style: GoogleFonts.inter(
                        color: primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    TextSpan(
                      text: ' et ',
                      style: GoogleFonts.inter(
                        color: themeController.textSecondaryColor,
                      ),
                    ),
                    TextSpan(
                      text: 'Politique de confidentialité',
                      style: GoogleFonts.inter(
                        color: primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
