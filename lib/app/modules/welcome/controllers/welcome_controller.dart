import 'package:get/get.dart';
import '../../../routes/app_routes.dart';

class WelcomeController extends GetxController {
  /// Navigate to login
  void goToLogin() {
    Get.toNamed(AppRoutes.login);
  }

  /// Navigate to church discovery/join
  void exploreChurches() {
    Get.toNamed(AppRoutes.churchDiscovery);
  }
}
