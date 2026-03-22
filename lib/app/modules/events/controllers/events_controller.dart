import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/utils/app_config.dart';
import '../../../data/demo/demo_data.dart';
import '../../../data/models/content_model.dart';
import '../../../data/repositories/content_repository.dart';
import '../../../data/services/session_service.dart';
import '../../home/controllers/home_controller.dart';

class EventsController extends GetxController {
  final ContentRepository _contentRepo = ContentRepository();
  final SessionService _session = Get.find<SessionService>();
  final AppConfig _config = AppConfig();
  final searchController = TextEditingController();

  final RxList<ContentModel> events = <ContentModel>[].obs;
  final Rx<ContentModel?> selectedEvent = Rx<ContentModel?>(null);

  final RxBool isLoading = false.obs;
  final RxBool isCreatingEvent = false.obs;
  final RxString searchQuery = ''.obs;
  final RxString selectedFilter = 'ALL'.obs;
  final Rxn<DateTime> selectedDay = Rxn<DateTime>();
  final Rx<DateTime> visibleMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
  ).obs;

  Worker? _searchWorker;
  Worker? _churchWorker;
  String? _lastHandledRouteEventId;

  String? get churchId => _session.currentChurchId.value;

  @override
  void onInit() {
    super.onInit();
    _searchWorker = debounce<String>(
      searchQuery,
      (_) => loadEvents(),
      time: const Duration(milliseconds: 450),
    );
    _churchWorker = ever<String?>(_session.currentChurchId, (churchId) {
      if (churchId == null || churchId.isEmpty) {
        events.clear();
        selectedEvent.value = null;
        return;
      }
      loadEvents();
    });
    loadEvents();
  }

  @override
  void onClose() {
    _searchWorker?.dispose();
    _churchWorker?.dispose();
    searchController.dispose();
    super.onClose();
  }

  String? consumePendingRouteEventId() {
    final args = Get.arguments;
    if (args is! Map) return null;
    final eventId = args['eventId']?.toString().trim() ?? '';
    if (eventId.isEmpty || eventId == _lastHandledRouteEventId) {
      return null;
    }
    _lastHandledRouteEventId = eventId;
    return eventId;
  }

  List<ContentModel> get upcomingEvents {
    final now = DateTime.now();
    return events.where((event) {
      final eventDate = event.eventDate;
      return eventDate == null || !eventDate.isBefore(now);
    }).toList()
      ..sort((a, b) {
        final left = a.eventDate ?? DateTime(2100);
        final right = b.eventDate ?? DateTime(2100);
        return left.compareTo(right);
      });
  }

  List<ContentModel> get pastEvents {
    final now = DateTime.now();
    return events.where((event) {
      final eventDate = event.eventDate;
      return eventDate != null && eventDate.isBefore(now);
    }).toList()
      ..sort((a, b) {
        final left = a.eventDate ?? DateTime(1970);
        final right = b.eventDate ?? DateTime(1970);
        return right.compareTo(left);
      });
  }

  List<ContentModel> get visibleEvents {
    final filter = selectedFilter.value;
    final DateTime? day = selectedDay.value;

    final List<ContentModel> baseList = switch (filter) {
      'PAST' => pastEvents,
      _ => upcomingEvents,
    };

    final filtered = baseList.where((event) {
      final price = event.price ?? 0;
      if (filter == 'FREE' && price > 0) return false;
      if (filter == 'PAID' && price <= 0) return false;
      if (filter == 'TODAY') {
        final now = DateTime.now();
        final eventDate = event.eventDate;
        if (eventDate == null) return false;
        if (!_isSameDay(eventDate, now)) return false;
      }
      if (day != null) {
        final eventDate = event.eventDate;
        if (eventDate == null || !_isSameDay(eventDate, day)) {
          return false;
        }
      }
      return true;
    }).toList();

    return filtered;
  }

  List<DateTime> get visibleMonthDays {
    final month = visibleMonth.value;
    final firstDay = DateTime(month.year, month.month, 1);
    final lastDay = DateTime(month.year, month.month + 1, 0);
    return List<DateTime>.generate(
      lastDay.day,
      (index) => DateTime(firstDay.year, firstDay.month, index + 1),
    );
  }

  Future<void> loadEvents() async {
    if (_config.isDemoMode) {
      final query = searchQuery.value.trim().toLowerCase();
      events.value = DemoData.demoEvents().where((event) {
        if (query.isEmpty) return true;
        return event.title.toLowerCase().contains(query) ||
            event.description.toLowerCase().contains(query);
      }).toList();
      return;
    }

    final currentChurchId = churchId;
    if (currentChurchId == null || currentChurchId.isEmpty) return;

    try {
      isLoading.value = true;
      final data = await _contentRepo.listContents(
        type: 'EVENT',
        churchId: currentChurchId,
        search: searchQuery.value.trim().isEmpty ? null : searchQuery.value,
        ordering: 'start_at',
      );
      events.value = _extractResults(data);
    } catch (e) {
      debugPrint('Error loading events: $e');
      if (events.isEmpty) {
        Get.snackbar(
          'Erreur',
          'Impossible de charger les événements.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadEventDetail(String eventId) async {
    if (_config.isDemoMode) {
      selectedEvent.value = DemoData.demoEvents().firstWhereOrNull(
        (event) => event.id == eventId,
      );
      return;
    }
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

  Future<void> refreshEvents() async {
    await loadEvents();
  }

  void updateSearch(String value) {
    searchQuery.value = value.trim();
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
    loadEvents();
  }

  void setFilter(String filter) {
    selectedFilter.value = filter;
  }

  void toggleDaySelection(DateTime date) {
    if (selectedDay.value != null && _isSameDay(selectedDay.value!, date)) {
      selectedDay.value = null;
      return;
    }
    selectedDay.value = date;
  }

  void changeMonth(int offset) {
    final current = visibleMonth.value;
    visibleMonth.value = DateTime(current.year, current.month + offset, 1);
  }

  bool hasEventOnDay(DateTime day) {
    return events.any((event) {
      final eventDate = event.eventDate;
      return eventDate != null && _isSameDay(eventDate, day);
    });
  }

  Future<ContentModel?> createEvent({
    required String title,
    required String description,
    required DateTime startAt,
    DateTime? endAt,
    String? location,
    String? coverImageUrl,
    bool isPublic = false,
    double? price,
    int? capacity,
  }) async {
    if (_config.isDemoMode) {
      final currentUser = _session.currentUser.value;
      final createdEvent = ContentModel(
        id: 'event-${DateTime.now().millisecondsSinceEpoch}',
        contentType: 'EVENT',
        title: title.trim(),
        description: description.trim(),
        mediaUrls: coverImageUrl?.trim().isNotEmpty == true
            ? [coverImageUrl!.trim()]
            : const [],
        thumbnailUrl: coverImageUrl?.trim().isNotEmpty == true
            ? coverImageUrl!.trim()
            : null,
        church: ChurchInfo(
          id: churchId ?? DemoData.demoChurchMini.id,
          name: currentUser?.currentChurch?.title ??
              DemoData.demoChurchMini.title,
          logoUrl:
              'https://ui-avatars.com/api/?name=Christ+Lumen&background=1d4ed8&color=fff',
        ),
        author: AuthorInfo(
          id: currentUser?.id ?? 'demo-user',
          name: currentUser?.name ?? 'Demo',
          avatarUrl: currentUser?.pictureUrl ?? '',
        ),
        likesCount: 0,
        commentsCount: 0,
        viewsCount: 0,
        createdAt: DateTime.now(),
        eventDate: startAt,
        location: location,
        price: price ?? 0,
      );
      events.insert(0, createdEvent);
      selectedEvent.value = createdEvent;
      Get.snackbar(
        'Evenement cree',
        'Votre evenement demo a ete ajoute avec succes.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return createdEvent;
    }

    final currentChurchId = churchId;
    if (currentChurchId == null || currentChurchId.isEmpty) {
      Get.snackbar(
        'Église requise',
        'Sélectionnez une église avant de créer un événement.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return null;
    }

    final normalizedPrice = price ?? 0;
    final payload = <String, dynamic>{
      'title': title.trim(),
      'description': description.trim(),
      'type': 'EVENT',
      'delivery_type': 'DIGITAL',
      'start_at': startAt.toIso8601String(),
      'is_public': isPublic,
      'published': true,
      'is_paid': normalizedPrice > 0,
      'price': normalizedPrice.toStringAsFixed(2),
      'currency': 'XAF',
      'allow_ticket_sales': normalizedPrice > 0,
    };

    if (endAt != null) {
      payload['end_at'] = endAt.toIso8601String();
    }
    if ((location ?? '').trim().isNotEmpty) {
      payload['location'] = location!.trim();
    }
    if ((coverImageUrl ?? '').trim().isNotEmpty) {
      payload['cover_image_url'] = coverImageUrl!.trim();
    }
    if (capacity != null && capacity > 0) {
      payload['capacity'] = capacity;
    }

    ContentModel? createdEvent;
    try {
      isCreatingEvent.value = true;
      final response =
          await _contentRepo.createContent(currentChurchId, payload);
      createdEvent = ContentModel.fromJson(response);
      await loadEvents();
    } catch (e) {
      debugPrint('Error creating event: $e');
      Get.snackbar(
        'Création impossible',
        'Vérifiez les informations de l’événement puis réessayez.',
        snackPosition: SnackPosition.BOTTOM,
      );
      rethrow;
    } finally {
      isCreatingEvent.value = false;
    }
    return createdEvent;
  }

  Future<void> toggleLike(String eventId) async {
    final index = events.indexWhere((item) => item.id == eventId);
    if (index == -1) return;

    final current = events[index];
    events[index] = current.copyWith(
      isLiked: !current.isLiked,
      likesCount: current.isLiked
          ? (current.likesCount > 0 ? current.likesCount - 1 : 0)
          : current.likesCount + 1,
    );

    if (selectedEvent.value?.id == eventId) {
      selectedEvent.value = events[index];
    }

    if (_config.isDemoMode) {
      return;
    }

    try {
      final response = await _contentRepo.toggleLike(eventId);
      final serverLiked = response['liked'] == true;
      final likesCount = response['likes_count'];
      final resolvedLikesCount = likesCount is int
          ? likesCount
          : int.tryParse(likesCount?.toString() ?? '');
      final next = events[index].copyWith(
        isLiked: serverLiked,
        likesCount: resolvedLikesCount ?? events[index].likesCount,
      );
      events[index] = next;
      if (selectedEvent.value?.id == eventId) {
        selectedEvent.value = next;
      }
    } catch (e) {
      events[index] = current;
      if (selectedEvent.value?.id == eventId) {
        selectedEvent.value = current;
      }
    }
  }

  Future<void> shareEvent(String eventId) async {
    await Clipboard.setData(
      ClipboardData(
        text:
            'Découvrez cet événement sur ChristLumen : https://app.christlumen.com/content/$eventId',
      ),
    );
    Get.snackbar(
      'Lien copié',
      'Le lien de l\'événement a été copié dans le presse-papiers.',
      snackPosition: SnackPosition.BOTTOM,
    );
    if (!_config.isDemoMode) {
      await _contentRepo.viewContent(eventId, source: 'SHARE');
    }
  }

  Future<void> shareEventToStory(ContentModel event) async {
    final currentChurchId = churchId;
    if (currentChurchId == null || currentChurchId.isEmpty) {
      Get.snackbar(
        'Eglise requise',
        'Selectionnez une eglise avant de partager une story.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final descriptionParts = <String>[
      event.title,
      if (event.description.trim().isNotEmpty) event.description.trim(),
      if (event.location?.trim().isNotEmpty == true)
        'Lieu: ${event.location!.trim()}',
      if (event.eventDate != null)
        'Date: ${event.eventDate!.toLocal().toString().split('.').first}',
    ];

    try {
      if (_config.isDemoMode) {
        final story = ContentModel(
          id: 'story-${DateTime.now().millisecondsSinceEpoch}',
          contentType: 'STORY',
          title: 'Story evenement',
          description: descriptionParts.join('\n'),
          mediaUrls: event.mediaUrls,
          thumbnailUrl: event.thumbnailUrl,
          church: event.church,
          author: AuthorInfo(
            id: _session.currentUser.value?.id ?? 'demo-user',
            name: _session.currentUser.value?.name ?? 'Demo',
            avatarUrl: _session.currentUser.value?.pictureUrl ?? '',
          ),
          createdAt: DateTime.now(),
        );
        if (Get.isRegistered<HomeController>()) {
          await Get.find<HomeController>().onStoryCreated(story);
        }
        Get.snackbar(
          'Story publiee',
          'L\'evenement est maintenant partage dans les stories.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      final response = await _contentRepo.createContent(currentChurchId, {
        'title': 'Story evenement',
        'description': descriptionParts.join('\n'),
        'type': 'STORY',
        'delivery_type': 'DIGITAL',
        if (event.thumbnailUrl?.trim().isNotEmpty == true)
          'cover_image_url': event.thumbnailUrl,
      });

      await _contentRepo.viewContent(event.id, source: 'STORY_SHARE');
      if (Get.isRegistered<HomeController>()) {
        await Get.find<HomeController>().onStoryCreated(
          ContentModel.fromJson(response),
        );
      }

      Get.snackbar(
        'Story publiee',
        'L\'evenement est maintenant partage dans les stories.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Partage impossible',
        'Impossible de publier cet evenement en story.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  List<ContentModel> _extractResults(Map<String, dynamic> data) {
    if (data.containsKey('results')) {
      final list = (data['results'] as List).cast<Map<String, dynamic>>();
      return list.map((e) => ContentModel.fromJson(e)).toList();
    }
    return [ContentModel.fromJson(data)];
  }

  bool _isSameDay(DateTime left, DateTime right) {
    return left.year == right.year &&
        left.month == right.month &&
        left.day == right.day;
  }
}
