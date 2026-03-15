import 'package:get/get.dart';
import '../controllers/church_controller.dart';

class ChurchBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<ChurchController>()) {
      Get.lazyPut<ChurchController>(() => ChurchController());
    }
  }
}
