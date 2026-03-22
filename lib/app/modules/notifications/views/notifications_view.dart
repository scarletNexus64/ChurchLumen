import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../data/models/notification_model.dart';
import '../controllers/notifications_controller.dart';

class NotificationsView extends GetView<NotificationsController> {
  const NotificationsView({super.key});

  static const List<Map<String, String>> _filters = [
    {'label': 'Toutes', 'value': 'ALL'},
    {'label': 'Non lues', 'value': 'UNREAD'},
    {'label': 'Social', 'value': 'SOCIAL'},
    {'label': 'Contenus', 'value': 'CONTENT'},
    {'label': 'Chats', 'value': 'CHAT'},
    {'label': 'Dons', 'value': 'DONATION'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          Obx(
            () => TextButton(
              onPressed: controller.isMarkingAll.value ||
                      controller.unreadCount.value == 0
                  ? null
                  : controller.markAllAsRead,
              child: controller.isMarkingAll.value
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Tout lire'),
            ),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.notifications.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return Column(
          children: [
            SizedBox(
              height: 54,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                scrollDirection: Axis.horizontal,
                itemBuilder: (context, index) {
                  final filter = _filters[index];
                  final selected =
                      controller.selectedFilter.value == filter['value'];
                  return ChoiceChip(
                    label: Text(
                      '${filter['label']} (${controller.countForFilter(filter['value']!)})',
                    ),
                    selected: selected,
                    onSelected: (_) => controller.setFilter(filter['value']!),
                    selectedColor: const Color(0xFFEEF2FF),
                    labelStyle: TextStyle(
                      color: selected
                          ? const Color(0xFF4338CA)
                          : const Color(0xFF4B5563),
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                    side: BorderSide(
                      color: selected
                          ? const Color(0xFF6366F1)
                          : const Color(0xFFE5E7EB),
                    ),
                  );
                },
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemCount: _filters.length,
              ),
            ),
            Expanded(
              child: controller.visibleNotifications.isEmpty
                  ? Center(
                      child: Text(
                        controller.notifications.isEmpty
                            ? 'Aucune notification disponible'
                            : 'Aucune notification pour ce filtre',
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: () =>
                          controller.loadNotifications(refresh: true),
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: controller.visibleNotifications.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = controller.visibleNotifications[index];
                          return Material(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => controller.openNotification(item),
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: item.isRead
                                        ? const Color(0xFFE5E7EB)
                                        : const Color(0xFF6366F1),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: item.isRead
                                            ? const Color(0xFFF3F4F6)
                                            : const Color(0xFFEEF2FF),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        _iconForType(item.type),
                                        color: item.isRead
                                            ? const Color(0xFF6B7280)
                                            : const Color(0xFF6366F1),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  item.title,
                                                  style: TextStyle(
                                                    fontWeight: item.isRead
                                                        ? FontWeight.w600
                                                        : FontWeight.w700,
                                                    color: const Color(
                                                      0xFF111827,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              if (!item.isRead)
                                                Container(
                                                  width: 10,
                                                  height: 10,
                                                  decoration:
                                                      const BoxDecoration(
                                                    color: Color(0xFF6366F1),
                                                    shape: BoxShape.circle,
                                                  ),
                                                ),
                                            ],
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            item.message,
                                            style: const TextStyle(
                                              color: Color(0xFF4B5563),
                                              height: 1.45,
                                            ),
                                          ),
                                          const SizedBox(height: 10),
                                          Wrap(
                                            spacing: 8,
                                            runSpacing: 8,
                                            crossAxisAlignment:
                                                WrapCrossAlignment.center,
                                            children: [
                                              _MetaPill(
                                                label: _actionLabel(item),
                                                highlighted:
                                                    _isActionable(item),
                                              ),
                                              Text(
                                                timeago.format(
                                                  item.createdAt,
                                                  locale: 'fr',
                                                ),
                                                style: const TextStyle(
                                                  color: Color(0xFF9CA3AF),
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Icon(
                                      Icons.chevron_right,
                                      color: _isActionable(item)
                                          ? const Color(0xFF6366F1)
                                          : const Color(0xFFD1D5DB),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        );
      }),
    );
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'SUCCESS':
        return Icons.check_circle_outline;
      case 'WARNING':
        return Icons.warning_amber_outlined;
      case 'ERROR':
        return Icons.error_outline;
      case 'OTP':
        return Icons.lock_outline;
      default:
        return Icons.notifications_none;
    }
  }

  bool _isActionable(NotificationModel item) {
    return item.contentId != null ||
        item.roomId != null ||
        item.donationId != null;
  }

  String _actionLabel(NotificationModel item) {
    if (item.interactionType == 'LIKE') {
      return 'Nouveau like';
    }
    if (item.interactionType == 'COMMENT') {
      return 'Nouveau commentaire';
    }
    if (item.interactionType == 'SHARE') {
      return 'Contenu partage';
    }
    if (item.interactionType == 'STORY_SHARE') {
      return 'Partage en story';
    }
    if (item.interactionType == 'TESTIMONY_APPROVED') {
      return 'Temoignage approuve';
    }
    if (item.interactionType == 'TESTIMONY_REJECTED') {
      return 'Temoignage refuse';
    }
    if (item.contentType == 'EVENT') {
      return 'Ouvrir l\'evenement';
    }
    if (item.roomAction == 'ROOM_REMOVED') {
      return 'Mise a jour du groupe';
    }
    if (item.roomAction == 'ROOM_ADDED') {
      return 'Nouveau groupe';
    }
    if (item.roomAction == 'NEW_MESSAGE') {
      return 'Nouveau message';
    }
    if (item.contentId != null && item.contentId!.isNotEmpty) {
      return 'Ouvrir le contenu';
    }
    if (item.roomId != null && item.roomId!.isNotEmpty) {
      return 'Ouvrir le chat';
    }
    if (item.donationId != null && item.donationId!.isNotEmpty) {
      return 'Voir les dons';
    }
    return 'Information';
  }
}

class _MetaPill extends StatelessWidget {
  final String label;
  final bool highlighted;

  const _MetaPill({required this.label, required this.highlighted});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: highlighted ? const Color(0xFFEEF2FF) : const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color:
              highlighted ? const Color(0xFF4338CA) : const Color(0xFF6B7280),
        ),
      ),
    );
  }
}
