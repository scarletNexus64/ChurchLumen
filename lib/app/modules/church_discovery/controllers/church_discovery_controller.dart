import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../routes/app_routes.dart';

class ChurchDiscoveryController extends GetxController {
  final AuthRepository _authRepo = AuthRepository();

  final TextEditingController phoneController = TextEditingController();
  final RxString selectedCountryCode = '+237'.obs;
  final RxBool isRegistering = true.obs;
  final RxBool isLoading = false.obs;

  @override
  void onClose() {
    phoneController.dispose();
    super.onClose();
  }

  void toggleMode() {
    isRegistering.value = !isRegistering.value;
  }

  /// Send OTP
  Future<void> sendOtp() async {
    final fullPhone = _normalizePhone(phoneController.text);
    if (fullPhone.isEmpty) {
      Get.snackbar(
        'Erreur',
        'Veuillez entrer votre numéro',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isLoading.value = true;
      final response = await _authRepo.sendOtp(fullPhone);
      final debugOtp = response['debug_otp']?.toString();

      Get.snackbar(
        debugOtp != null && debugOtp.isNotEmpty ? 'Code de test' : 'Succès',
        debugOtp != null && debugOtp.isNotEmpty
            ? 'OTP: $debugOtp'
            : 'Code OTP envoyé sur votre WhatsApp',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: debugOtp != null && debugOtp.isNotEmpty
            ? Colors.orange
            : Colors.green,
        colorText: Colors.white,
      );

      Get.toNamed(AppRoutes.verifyOtp, arguments: fullPhone);
    } catch (e) {
      Get.snackbar('Erreur', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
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
}
