import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/user_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/services/session_service.dart';
import '../../../routes/app_routes.dart';

class AuthController extends GetxController {
  final AuthRepository _authRepo = AuthRepository();
  final SessionService _session = Get.find<SessionService>();

  // Text controllers
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final otpController = TextEditingController();

  // Observable variables
  final isLoading = false.obs;
  final otpSent = false.obs;
  final selectedCountryCode = '+237'.obs;

  // Current user
  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);

  @override
  void onClose() {
    phoneController.dispose();
    emailController.dispose();
    otpController.dispose();
    super.onClose();
  }

  /// Send OTP to phone number via backend API
  Future<void> sendOtp() async {
    final fullPhone = _normalizePhone(phoneController.text);
    final email = _normalizeEmail(emailController.text);

    if (fullPhone.isEmpty) {
      _showError('Veuillez entrer votre numéro de téléphone');
      return;
    }
    if (emailController.text.trim().isNotEmpty && email == null) {
      _showError('Veuillez entrer un email valide');
      return;
    }

    try {
      isLoading.value = true;

      final response = await _authRepo.sendOtp(fullPhone, email: email);

      otpSent.value = true;
      final channels = (response['channels'] as List?)
              ?.map((channel) => channel.toString())
              .toList() ??
          <String>[];

      final debugOtp = response['debug_otp']?.toString();
      if (debugOtp != null && debugOtp.isNotEmpty) {
        Get.snackbar(
          'Code de test',
          'OTP: $debugOtp',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          duration: const Duration(seconds: 5),
        );
      } else {
        Get.snackbar(
          'Succès',
          _deliverySuccessMessage(channels, email: email),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.colorScheme.primary,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }

      Get.toNamed(
        AppRoutes.verifyOtp,
        arguments: {
          'phone': fullPhone,
          'email': email,
          'channels': channels,
        },
      );
    } catch (e) {
      _showError(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  /// Resend OTP for a known full phone number
  Future<void> resendOtp(String fullPhone, {String? email}) async {
    final normalizedPhone = _normalizePhone(fullPhone);
    final normalizedEmail = _normalizeEmail(email);

    if (normalizedPhone.isEmpty) {
      _showError('Numéro invalide');
      return;
    }

    try {
      isLoading.value = true;
      final response = await _authRepo.sendOtp(
        normalizedPhone,
        email: normalizedEmail,
      );
      final channels = (response['channels'] as List?)
              ?.map((channel) => channel.toString())
              .toList() ??
          <String>[];
      final debugOtp = response['debug_otp']?.toString();
      Get.snackbar(
        debugOtp != null && debugOtp.isNotEmpty ? 'Code de test' : 'Succès',
        debugOtp != null && debugOtp.isNotEmpty
            ? 'OTP: $debugOtp'
            : _deliverySuccessMessage(channels, email: normalizedEmail),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: debugOtp != null && debugOtp.isNotEmpty
            ? Colors.orange
            : Get.theme.colorScheme.primary,
        colorText: Colors.white,
      );
    } catch (e) {
      _showError(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  /// Verify OTP and authenticate user
  Future<void> verifyOtp(String phone, {String? email}) async {
    final normalizedPhone = _normalizePhone(phone);
    final otp = otpController.text.replaceAll(RegExp(r'\D'), '');
    final normalizedEmail = _normalizeEmail(email);

    if (otp.isEmpty || otp.length != 6) {
      _showError('Veuillez entrer le code à 6 chiffres');
      return;
    }
    if (normalizedPhone.isEmpty) {
      _showError('Numéro de téléphone invalide');
      return;
    }

    try {
      isLoading.value = true;

      final response = await _authRepo.verifyOtp(
        normalizedPhone,
        otp,
        email: normalizedEmail,
      );

      if (response['success'] == true) {
        await _session.saveTokens(
          accessToken: response['access'],
          refreshToken: response['refresh'],
        );

        final user = UserModel.fromJson(response['user']);
        currentUser.value = user;
        await _session.setCurrentUser(user);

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
      await _session.hydrate();
      final cached = _session.currentUser.value;
      if (cached != null) {
        currentUser.value = cached;
      }

      currentUser.value = await _authRepo.getCurrentUser();
      await _session.setCurrentUser(currentUser.value!);
    } catch (e) {
      debugPrint('Error loading user: $e');
    }
  }

  /// Update user profile
  Future<bool> updateProfile(Map<String, dynamic> data) async {
    try {
      isLoading.value = true;
      currentUser.value = await _authRepo.updateProfile(data);
      await _session.setCurrentUser(currentUser.value!);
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
    await _session.clearSession();
    currentUser.value = null;
    Get.offAllNamed(AppRoutes.login);
  }

  /// Check if user is authenticated
  Future<bool> checkAuth() async {
    await _session.hydrate();
    return _session.isAuthenticated.value;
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

  String _normalizePhone(String rawInput) {
    final input = rawInput.trim();
    if (input.isEmpty) return '';

    final digits = input.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return '';

    if (input.startsWith('+')) {
      return '+$digits';
    }

    final country = selectedCountryCode.value.replaceAll(RegExp(r'\D'), '');
    if (country.isNotEmpty && digits.startsWith(country)) {
      return '+$digits';
    }

    final local = digits.replaceFirst(RegExp(r'^0+'), '');
    if (local.isEmpty) return '';
    if (country.isEmpty) return '+$local';

    return '+$country$local';
  }

  String? _normalizeEmail(String? rawInput) {
    final input = rawInput?.trim() ?? '';
    if (input.isEmpty) return null;

    final normalized = input.toLowerCase();
    return GetUtils.isEmail(normalized) ? normalized : null;
  }

  String _deliverySuccessMessage(List<String> channels, {String? email}) {
    if (channels.contains('whatsapp') && channels.contains('email')) {
      return 'Code OTP envoyé sur WhatsApp et par email';
    }
    if (channels.contains('email') || (email != null && email.isNotEmpty)) {
      return 'Code OTP envoyé par email';
    }
    return 'Code OTP envoyé sur votre WhatsApp';
  }
}
