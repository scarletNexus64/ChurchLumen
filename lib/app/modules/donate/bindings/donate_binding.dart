import 'package:get/get.dart';

import '../controllers/donate_controller.dart';

class DonateBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<DonateController>()) {
      Get.lazyPut<DonateController>(() => DonateController());
    }
  }
}
