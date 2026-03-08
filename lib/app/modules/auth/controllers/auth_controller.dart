import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/values/app_strings.dart';
import '../../../data/services/api_service.dart';
import '../../../data/services/storage_service.dart';
import '../../../routes/app_routes.dart';

class AuthController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();
  final StorageService _storage = Get.find<StorageService>();

  // Text controllers
  final phoneController = TextEditingController();
  final otpController = TextEditingController();

  // Observable variables
  final isLoading = false.obs;
  final otpSent = false.obs;
  final selectedCountryCode = '+243'.obs;

  // For development - simulate OTP
  final generatedOtp = ''.obs;

  @override
  void onClose() {
    phoneController.dispose();
    otpController.dispose();
    super.onClose();
  }

  /// Send OTP to phone number
  Future<void> sendOtp() async {
    final phone = phoneController.text.trim();

    if (phone.isEmpty) {
      Get.snackbar(
        'Erreur',
        'Veuillez entrer votre numéro de téléphone',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Colors.white,
      );
      return;
    }

    try {
      isLoading.value = true;

      // Simulate OTP sending (for development)
      await Future.delayed(const Duration(seconds: 2));

      // Generate random 6-digit OTP
      generatedOtp.value = (100000 + (DateTime.now().millisecond * 999)).toString().substring(0, 6);

      otpSent.value = true;

      Get.snackbar(
        'Succès',
        'Code OTP envoyé: ${generatedOtp.value}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.primary,
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
      );

      final fullPhone = '${selectedCountryCode.value}$phone';
      Get.toNamed(AppRoutes.verifyOtp, arguments: fullPhone);

      // TODO: Replace with actual API call when backend is ready
      /*
      final response = await _apiService.post(
        '/auth/send-otp/',
        data: {'phone_number': '${selectedCountryCode.value}$phone'},
      );

      if (response.statusCode == 200) {
        otpSent.value = true;
        Get.snackbar(
          AppStrings.success,
          AppStrings.otpSent,
          snackPosition: SnackPosition.BOTTOM,
        );
        Get.toNamed(AppRoutes.verifyOtp, arguments: fullPhone);
      }
      */
    } catch (e) {
      Get.snackbar(
        'Erreur',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Verify OTP and authenticate
  Future<void> verifyOtp(String phone) async {
    final otp = otpController.text.trim();

    if (otp.isEmpty || otp.length != 6) {
      Get.snackbar(
        'Erreur',
        'Veuillez entrer le code à 6 chiffres',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Colors.white,
      );
      return;
    }

    try {
      isLoading.value = true;

      // Simulate OTP verification (for development)
      await Future.delayed(const Duration(seconds: 2));

      // Skip OTP verification for UI/UX testing - accept any 6-digit code
      // Check if OTP matches
      // if (otp == generatedOtp.value) {
        // Save mock tokens
        await _storage.saveToken('mock_access_token_${DateTime.now().millisecondsSinceEpoch}');
        await _storage.saveRefreshToken('mock_refresh_token');
        await _storage.saveUserId('user_${phone}');

        Get.snackbar(
          'Succès',
          'Connexion réussie !',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.colorScheme.primary,
          colorText: Colors.white,
        );

        // Navigate to church setup (Step 1 of onboarding)
        Get.offAllNamed(AppRoutes.churchSetup);
      // } else {
      //   Get.snackbar(
      //     'Erreur',
      //     'Code OTP incorrect',
      //     snackPosition: SnackPosition.BOTTOM,
      //     backgroundColor: Get.theme.colorScheme.error,
      //     colorText: Colors.white,
      //   );
      // }

      // TODO: Replace with actual API call when backend is ready
      /*
      final response = await _apiService.post(
        '/auth/verify-otp/',
        data: {
          'phone_number': phone,
          'otp': otp,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;

        // Save tokens
        await _storage.saveToken(data['access']);
        await _storage.saveRefreshToken(data['refresh']);
        await _storage.saveUserId(data['user']['id']);

        Get.snackbar(
          AppStrings.success,
          AppStrings.otpVerified,
          snackPosition: SnackPosition.BOTTOM,
        );

        // Navigate to home
        Get.offAllNamed(AppRoutes.home);
      }
      */
    } catch (e) {
      Get.snackbar(
        'Erreur',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Logout
  Future<void> logout() async {
    await _storage.clearAll();
    Get.offAllNamed(AppRoutes.login);
  }
}
