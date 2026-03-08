import 'package:get/get.dart';
import '../controllers/church_discovery_controller.dart';

class ChurchDiscoveryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ChurchDiscoveryController>(
      () => ChurchDiscoveryController(),
    );
  }
}
