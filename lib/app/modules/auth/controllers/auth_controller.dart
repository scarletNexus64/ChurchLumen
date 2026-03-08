import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/user_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/services/storage_service.dart';
import '../../../routes/app_routes.dart';

class AuthController extends GetxController {
  final AuthRepository _authRepo = AuthRepository();
  final StorageService _storage = Get.find<StorageService>();

  // Text controllers
  final phoneController = TextEditingController();
  final otpController = TextEditingController();

  // Observable variables
  final isLoading = false.obs;
  final otpSent = false.obs;
  final selectedCountryCode = '+243'.obs;

  // Current user
  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);

  @override
  void onClose() {
    phoneController.dispose();
    otpController.dispose();
    super.onClose();
  }

  /// Send OTP to phone number via backend API
  Future<void> sendOtp() async {
    final phone = phoneController.text.trim();

    if (phone.isEmpty) {
      _showError('Veuillez entrer votre numéro de téléphone');
      return;
    }

    final fullPhone = '${selectedCountryCode.value}$phone';

    try {
      isLoading.value = true;

      await _authRepo.sendOtp(fullPhone);

      otpSent.value = true;

      Get.snackbar(
        'Succès',
        'Code OTP envoyé sur votre WhatsApp',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.primary,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );

      Get.toNamed(AppRoutes.verifyOtp, arguments: fullPhone);
    } catch (e) {
      _showError(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  /// Verify OTP and authenticate user
  Future<void> verifyOtp(String phone) async {
    final otp = otpController.text.trim();

    if (otp.isEmpty || otp.length != 6) {
      _showError('Veuillez entrer le code à 6 chiffres');
      return;
    }

    try {
      isLoading.value = true;

      final response = await _authRepo.verifyOtp(phone, otp);

      if (response['success'] == true) {
        // Save JWT tokens securely
        await _storage.saveToken(response['access']);
        await _storage.saveRefreshToken(response['refresh']);

        // Save user data
        final user = UserModel.fromJson(response['user']);
        currentUser.value = user;
        await _storage.saveUserId(user.id);

        Get.snackbar(
          'Succès',
          'Connexion réussie !',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.colorScheme.primary,
          colorText: Colors.white,
        );

        final isNewUser = response['is_new_user'] == true;

        if (isNewUser || user.currentChurch == null) {
          // New user or no church → go to church setup
          Get.offAllNamed(AppRoutes.churchSetup);
        } else {
          // Existing user with church → go to home
          if (user.currentChurch != null) {
            await _storage.saveCurrentChurchId(user.currentChurch!.id);
          }
          Get.offAllNamed(AppRoutes.home);
        }
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  /// Load current user profile
  Future<void> loadCurrentUser() async {
    try {
      currentUser.value = await _authRepo.getCurrentUser();
      if (currentUser.value?.currentChurch != null) {
        await _storage.saveCurrentChurchId(currentUser.value!.currentChurch!.id);
      }
    } catch (e) {
      debugPrint('Error loading user: $e');
    }
  }

  /// Update user profile
  Future<bool> updateProfile(Map<String, dynamic> data) async {
    try {
      isLoading.value = true;
      currentUser.value = await _authRepo.updateProfile(data);
      Get.snackbar(
        'Succès',
        'Profil mis à jour',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      return true;
    } catch (e) {
      _showError(e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Logout
  Future<void> logout() async {
    await _storage.clearAll();
    currentUser.value = null;
    Get.offAllNamed(AppRoutes.login);
  }

  /// Check if user is authenticated
  Future<bool> checkAuth() async {
    return await _storage.isAuthenticated();
  }

  /// Show error snackbar
  void _showError(String message) {
    Get.snackbar(
      'Erreur',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Get.theme.colorScheme.error,
      colorText: Colors.white,
    );
  }
}
