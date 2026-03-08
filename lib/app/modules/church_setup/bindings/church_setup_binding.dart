import 'package:get/get.dart';

import '../controllers/church_setup_controller.dart';

class ChurchSetupBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ChurchSetupController>(
      () => ChurchSetupController(),
    );
  }
}
