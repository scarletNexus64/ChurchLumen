import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import '../../../controllers/theme_controller.dart';
import '../../../core/values/app_values.dart';
import '../controllers/auth_controller.dart';

class VerifyOtpView extends GetView<AuthController> {
  const VerifyOtpView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final primaryColor = themeController.primaryColor.value;
    final args = Get.arguments;
    final payload = args is Map ? Map<String, dynamic>.from(args) : null;
    final phone = payload?['phone']?.toString() ?? (args as String? ?? '');
    final email = payload?['email']?.toString();
    final channels = (payload?['channels'] as List?)
            ?.map((channel) => channel.toString())
            .toList() ??
        <String>[];

    // Timer for resend countdown
    final RxInt countdown = 60.obs;
    final RxBool canResend = false.obs;

    Timer.periodic(const Duration(seconds: 1), (timer) {
      if (countdown.value > 0) {
        countdown.value--;
      } else {
        canResend.value = true;
        timer.cancel();
      }
    });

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

              const SizedBox(height: 40),

              // Illustration
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.mark_email_read_rounded,
                  size: 60,
                  color: primaryColor,
                ),
              ),

              const SizedBox(height: 40),

              // Title
              Text(
                'Vérification',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: themeController.textPrimaryColor,
                ),
              ),

              const SizedBox(height: 12),

              // Subtitle
              Text.rich(
                TextSpan(
                  text: 'Nous avons envoyé un code à 6 chiffres au\n',
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    color: themeController.textSecondaryColor,
                    height: 1.6,
                  ),
                  children: [
                    TextSpan(
                      text: phone,
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        color: themeController.textPrimaryColor,
                      ),
                    ),
                    if (email != null && email.isNotEmpty)
                      TextSpan(
                        text: '\n$email',
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w600,
                          color: themeController.textPrimaryColor,
                        ),
                      ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 50),

              // PIN Code Input
              PinCodeTextField(
                appContext: context,
                length: 6,
                controller: controller.otpController,
                keyboardType: TextInputType.number,
                animationType: AnimationType.scale,
                pinTheme: PinTheme(
                  shape: PinCodeFieldShape.box,
                  borderRadius: BorderRadius.circular(12),
                  fieldHeight: 56,
                  fieldWidth: 48,
                  activeFillColor: themeController.surfaceColor,
                  inactiveFillColor: themeController.surfaceColor,
                  selectedFillColor: themeController.surfaceColor,
                  activeColor: primaryColor,
                  inactiveColor: themeController.borderColor,
                  selectedColor: primaryColor,
                ),
                cursorColor: primaryColor,
                animationDuration: const Duration(milliseconds: 300),
                backgroundColor: Colors.transparent,
                enableActiveFill: true,
                textStyle: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: themeController.textPrimaryColor,
                ),
                onCompleted: (code) {
                  // Auto verify when complete
                  controller.verifyOtp(phone, email: email);
                },
                onChanged: (value) {},
              ),

              const SizedBox(height: 40),

              // Verify Button
              Obx(
                () => SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: controller.isLoading.value
                        ? null
                        : () => controller.verifyOtp(phone, email: email),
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
                        : Text(
                            'Vérifier',
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Resend Code
              Obx(
                () => Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Code non reçu ? ',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: themeController.textSecondaryColor,
                      ),
                    ),
                    if (canResend.value)
                      TextButton(
                        onPressed: () {
                          controller.resendOtp(phone, email: email);
                          countdown.value = 60;
                          canResend.value = false;
                        },
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'Renvoyer',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: primaryColor,
                          ),
                        ),
                      )
                    else
                      Text(
                        'Renvoyer dans ${countdown.value}s',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: themeController.textSecondaryColor,
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Helper text
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: primaryColor.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, size: 20, color: primaryColor),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _helperMessage(channels,
                            hasEmail: email?.isNotEmpty ?? false),
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: themeController.textPrimaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _helperMessage(List<String> channels, {required bool hasEmail}) {
    if (channels.contains('whatsapp') && channels.contains('email')) {
      return 'Verifiez vos messages WhatsApp et votre boite mail pour le code OTP';
    }
    if (channels.contains('email') || hasEmail) {
      return 'Verifiez votre boite mail pour le code OTP';
    }
    return 'Verifiez vos messages WhatsApp pour le code OTP';
  }
}
