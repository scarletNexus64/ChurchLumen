import 'package:get/get.dart';

import '../controllers/events_controller.dart';

class EventsBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<EventsController>()) {
      Get.lazyPut<EventsController>(() => EventsController());
    }
  }
}
