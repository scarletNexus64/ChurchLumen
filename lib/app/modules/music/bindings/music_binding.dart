import 'package:get/get.dart';

import '../controllers/music_controller.dart';

class MusicBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<MusicController>()) {
      Get.lazyPut<MusicController>(() => MusicController());
    }
  }
}
