import 'package:get/get.dart';
import '../controllers/content_controller.dart';

class ContentBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<ContentController>()) {
      Get.lazyPut<ContentController>(() => ContentController());
    }
  }
}
