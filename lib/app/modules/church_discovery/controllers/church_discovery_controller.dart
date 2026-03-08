import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/services/storage_service.dart';
import '../../../routes/app_routes.dart';

class ChurchDiscoveryController extends GetxController {
  final AuthRepository _authRepo = AuthRepository();
  final StorageService _storage = Get.find<StorageService>();

  final TextEditingController phoneController = TextEditingController();
  final RxString selectedCountryCode = '+243'.obs;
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
    final phone = phoneController.text.trim();
    if (phone.isEmpty) {
      Get.snackbar('Erreur', 'Veuillez entrer votre numéro',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    final fullPhone = '${selectedCountryCode.value}$phone';

    try {
      isLoading.value = true;
      await _authRepo.sendOtp(fullPhone);

      Get.snackbar(
        'Succès',
        'Code OTP envoyé sur votre WhatsApp',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      Get.toNamed(AppRoutes.verifyOtp, arguments: fullPhone);
    } catch (e) {
      Get.snackbar('Erreur', e.toString(),
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }
}
