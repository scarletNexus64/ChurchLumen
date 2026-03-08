import 'package:get/get.dart';
import '../controllers/home_controller.dart';
import '../../content/controllers/content_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(() => HomeController());
    // Use put instead of lazyPut to initialize ContentController immediately
    // since ContentView is displayed right away in the first tab
    Get.put<ContentController>(ContentController());
  }
}
