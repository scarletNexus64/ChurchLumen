import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/content_model.dart';
import '../../../data/repositories/content_repository.dart';
import '../../../data/services/storage_service.dart';

class EventsController extends GetxController {
  final ContentRepository _contentRepo = ContentRepository();
  final StorageService _storage = Get.find<StorageService>();

  // Events data (events are content with type 'EVENT')
  final RxList<ContentModel> upcomingEvents = <ContentModel>[].obs;
  final RxList<ContentModel> pastEvents = <ContentModel>[].obs;
  final Rx<ContentModel?> selectedEvent = Rx<ContentModel?>(null);

  // Loading
  final RxBool isLoading = false.obs;

  String? get churchId => _storage.getCurrentChurchId();

  @override
  void onInit() {
    super.onInit();
    loadEvents();
  }

  /// Load upcoming events
  Future<void> loadEvents() async {
    try {
      isLoading.value = true;
      final data = await _contentRepo.listContents(type: 'EVENT');
      final results = _extractResults(data);

      final now = DateTime.now();
      upcomingEvents.value = results.where((e) {
        if (e.eventDate == null) return true;
        return e.eventDate!.isAfter(now);
      }).toList();

      pastEvents.value = results.where((e) {
        if (e.eventDate == null) return false;
        return e.eventDate!.isBefore(now);
      }).toList();
    } catch (e) {
      debugPrint('Error loading events: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Load event details
  Future<void> loadEventDetail(String eventId) async {
    try {
      isLoading.value = true;
      final data = await _contentRepo.getContentDetail(eventId);
      selectedEvent.value = ContentModel.fromJson(data);
      await _contentRepo.viewContent(eventId);
    } catch (e) {
      debugPrint('Error loading event detail: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Refresh events
  Future<void> refreshEvents() async {
    await loadEvents();
  }

  List<ContentModel> _extractResults(Map<String, dynamic> data) {
    if (data.containsKey('results')) {
      final list = (data['results'] as List).cast<Map<String, dynamic>>();
      return list.map((e) => ContentModel.fromJson(e)).toList();
    }
    return [ContentModel.fromJson(data)];
  }
}
