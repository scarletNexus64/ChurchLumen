import 'package:get/get.dart';

import '../controllers/testimonies_controller.dart';

class TestimoniesBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<TestimoniesController>()) {
      Get.lazyPut<TestimoniesController>(() => TestimoniesController());
    }
  }
}
