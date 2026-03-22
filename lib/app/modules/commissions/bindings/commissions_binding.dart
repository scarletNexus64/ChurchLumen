import 'package:get/get.dart';

import '../controllers/commissions_controller.dart';

class CommissionsBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<CommissionsController>()) {
      Get.lazyPut<CommissionsController>(() => CommissionsController());
    }
  }
}
