import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/utils/app_config.dart';
import '../../../core/values/app_values.dart';
import '../../../data/demo/demo_data.dart';
import '../../../data/models/notification_model.dart';
import '../../../data/repositories/feature_repositories.dart';
import '../../../data/services/cache_service.dart';
import '../../../routes/app_routes.dart';

class NotificationsController extends GetxController {
  final NotificationRepository _repository = NotificationRepository();
  final CacheService _cache = Get.find<CacheService>();
  final AppConfig _config = AppConfig();

  final RxList<NotificationModel> notifications = <NotificationModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isMarkingAll = false.obs;
  final RxInt unreadCount = 0.obs;
  final RxString selectedFilter = 'ALL'.obs;

  List<NotificationModel> get visibleNotifications {
    switch (selectedFilter.value) {
      case 'UNREAD':
        return notifications.where((item) => !item.isRead).toList();
      case 'CONTENT':
        return notifications
            .where(
                (item) => item.contentId != null && item.contentId!.isNotEmpty)
            .toList();
      case 'SOCIAL':
        return notifications
            .where(
              (item) =>
                  item.interactionType != null &&
                  item.interactionType!.isNotEmpty,
            )
            .toList();
      case 'CHAT':
        return notifications
            .where(
              (item) =>
                  (item.roomId != null && item.roomId!.isNotEmpty) ||
                  (item.roomAction != null && item.roomAction!.isNotEmpty),
            )
            .toList();
      case 'DONATION':
        return notifications
            .where(
              (item) => item.donationId != null && item.donationId!.isNotEmpty,
            )
            .toList();
      default:
        return notifications;
    }
  }

  @override
  void onInit() {
    super.onInit();
    loadNotifications();
  }

  Future<void> loadNotifications({bool refresh = false}) async {
    if (_config.isDemoMode) {
      notifications.value = DemoData.demoNotifications();
      unreadCount.value = notifications.where((item) => !item.isRead).length;
      return;
    }

    final cached = _cache.readMap(
      'notifications',
      scope: 'user',
      allowStale: false,
    );
    if (!refresh && cached != null && cached['results'] is List) {
      notifications.value = (cached['results'] as List)
          .whereType<Map<String, dynamic>>()
          .map(NotificationModel.fromJson)
          .toList();
      unreadCount.value = cached['unread_count'] is int
          ? cached['unread_count'] as int
          : notifications.where((item) => !item.isRead).length;
    }

    try {
      isLoading.value = true;
      final data = await _repository.getNotifications();
      notifications.value = _extractNotifications(data);
      unreadCount.value = data['unread_count'] is int
          ? data['unread_count'] as int
          : notifications.where((item) => !item.isRead).length;
      await _cache.saveMap(
        'notifications',
        data,
        scope: 'user',
        ttlSeconds: AppValues.shortCacheDuration,
      );
    } catch (e) {
      debugPrint('Error loading notifications: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> markAsRead(String notificationId) async {
    final index = notifications.indexWhere((item) => item.id == notificationId);
    if (index == -1 || notifications[index].isRead) return;

    notifications[index] = notifications[index].copyWith(isRead: true);
    unreadCount.value = notifications.where((item) => !item.isRead).length;

    if (_config.isDemoMode) {
      return;
    }

    try {
      await _repository.markAsRead(notificationId);
      await _persistCache();
    } catch (e) {
      debugPrint('Error marking notification as read: $e');
      notifications[index] = notifications[index].copyWith(isRead: false);
      unreadCount.value = notifications.where((item) => !item.isRead).length;
    }
  }

  Future<void> openNotification(NotificationModel notification) async {
    await markAsRead(notification.id);

    final contentType = notification.contentType;
    if (contentType == 'EVENT' &&
        notification.contentId != null &&
        notification.contentId!.isNotEmpty) {
      Get.toNamed(
        AppRoutes.events,
        arguments: {'eventId': notification.contentId},
      );
      return;
    }

    if (notification.contentId != null && notification.contentId!.isNotEmpty) {
      Get.toNamed(
        AppRoutes.content,
        arguments: {
          'contentId': notification.contentId,
          'contentType': notification.contentType,
        },
      );
      return;
    }

    if (notification.testimonyId != null &&
        notification.testimonyId!.isNotEmpty) {
      Get.toNamed(
        AppRoutes.testimonies,
        arguments: {'testimonyId': notification.testimonyId},
      );
      return;
    }

    if (notification.roomId != null && notification.roomId!.isNotEmpty) {
      Get.toNamed(
        AppRoutes.chatRooms,
        arguments: {'roomId': notification.roomId},
      );
      return;
    }

    if (notification.donationId != null &&
        notification.donationId!.isNotEmpty) {
      Get.toNamed(AppRoutes.donate);
      return;
    }

    Get.snackbar(
      'Notification lue',
      'Aucune action directe n\'est disponible pour cette notification.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  int countForFilter(String filter) {
    switch (filter) {
      case 'UNREAD':
        return notifications.where((item) => !item.isRead).length;
      case 'CONTENT':
        return notifications
            .where(
                (item) => item.contentId != null && item.contentId!.isNotEmpty)
            .length;
      case 'SOCIAL':
        return notifications
            .where(
              (item) =>
                  item.interactionType != null &&
                  item.interactionType!.isNotEmpty,
            )
            .length;
      case 'CHAT':
        return notifications
            .where(
              (item) =>
                  (item.roomId != null && item.roomId!.isNotEmpty) ||
                  (item.roomAction != null && item.roomAction!.isNotEmpty),
            )
            .length;
      case 'DONATION':
        return notifications
            .where(
              (item) => item.donationId != null && item.donationId!.isNotEmpty,
            )
            .length;
      default:
        return notifications.length;
    }
  }

  void setFilter(String filter) {
    selectedFilter.value = filter;
  }

  Future<void> markAllAsRead() async {
    if (isMarkingAll.value || unreadCount.value == 0) return;

    final previous = notifications.toList();
    notifications.value =
        notifications.map((item) => item.copyWith(isRead: true)).toList();
    unreadCount.value = 0;

    if (_config.isDemoMode) {
      return;
    }

    try {
      isMarkingAll.value = true;
      await _repository.markAllAsRead();
      await _persistCache();
    } catch (e) {
      debugPrint('Error marking all notifications as read: $e');
      notifications.value = previous;
      unreadCount.value = previous.where((item) => !item.isRead).length;
    } finally {
      isMarkingAll.value = false;
    }
  }

  List<NotificationModel> _extractNotifications(Map<String, dynamic> data) {
    final raw = data['results'];
    if (raw is! List) return <NotificationModel>[];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(NotificationModel.fromJson)
        .toList();
  }

  Future<void> _persistCache() async {
    await _cache.saveMap(
      'notifications',
      {
        'results': notifications
            .map(
              (item) => {
                'id': item.id,
                'title': item.title,
                'message': item.message,
                'type': item.type,
                'channel': item.channel,
                'is_read': item.isRead,
                'sent': item.sent,
                'created_at': item.createdAt.toIso8601String(),
                'meta': item.meta,
              },
            )
            .toList(),
        'unread_count': unreadCount.value,
      },
      scope: 'user',
      ttlSeconds: AppValues.shortCacheDuration,
    );
  }
}
