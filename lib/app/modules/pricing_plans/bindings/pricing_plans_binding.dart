import 'package:get/get.dart';

import '../controllers/pricing_plans_controller.dart';

class PricingPlansBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PricingPlansController>(
      () => PricingPlansController(),
    );
  }
}
