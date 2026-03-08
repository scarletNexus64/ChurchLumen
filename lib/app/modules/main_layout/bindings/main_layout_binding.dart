import 'package:get/get.dart';
import '../controllers/main_layout_controller.dart';
import '../../home/bindings/home_binding.dart';
import '../../music/bindings/music_binding.dart';
import '../../events/bindings/events_binding.dart';
import '../../chat/bindings/chat_binding.dart';
import '../../profile/bindings/profile_binding.dart';

class MainLayoutBinding extends Bindings {
  @override
  void dependencies() {
    // Main layout controller
    Get.lazyPut<MainLayoutController>(() => MainLayoutController());

    // All tab bindings
    HomeBinding().dependencies();
    MusicBinding().dependencies();
    EventsBinding().dependencies();
    ChatBinding().dependencies();
    ProfileBinding().dependencies();
  }
}
