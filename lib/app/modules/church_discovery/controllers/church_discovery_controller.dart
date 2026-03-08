import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChurchDiscoveryController extends GetxController {
  final TextEditingController phoneController = TextEditingController();
  final RxString selectedCountryCode = '+243'.obs;
  final RxBool isRegistering = true.obs; // true = register, false = login

  @override
  void onClose() {
    phoneController.dispose();
    super.onClose();
  }

  void toggleMode() {
    isRegistering.value = !isRegistering.value;
  }
}
