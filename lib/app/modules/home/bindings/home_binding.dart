import 'package:get/get.dart';
import '../controllers/home_controller.dart';
import '../../content/controllers/content_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<HomeController>()) {
      Get.lazyPut<HomeController>(() => HomeController());
    }
    if (!Get.isRegistered<ContentController>()) {
      // Initialize immediately because ContentView is reachable from the main flow.
      Get.put<ContentController>(ContentController());
    }
  }
}
