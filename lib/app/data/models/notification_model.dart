class NotificationModel {
  final String id;
  final String title;
  final String message;
  final String type;
  final String channel;
  final bool isRead;
  final bool sent;
  final DateTime createdAt;
  final Map<String, dynamic> meta;

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.channel,
    required this.isRead,
    required this.sent,
    required this.createdAt,
    this.meta = const {},
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      type: json['type']?.toString() ?? 'INFO',
      channel: json['channel']?.toString() ?? 'IN_APP',
      isRead: json['is_read'] == true,
      sent: json['sent'] == true,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
      meta: json['meta'] is Map<String, dynamic>
          ? json['meta'] as Map<String, dynamic>
          : const {},
    );
  }

  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      id: id,
      title: title,
      message: message,
      type: type,
      channel: channel,
      isRead: isRead ?? this.isRead,
      sent: sent,
      createdAt: createdAt,
      meta: meta,
    );
  }

  String? get contentId => meta['content_id']?.toString();
  String? get contentType => meta['content_type']?.toString();
  String? get churchId => meta['church_id']?.toString();
  String? get roomId => meta['room_id']?.toString();
  String? get roomAction => meta['room_action']?.toString();
  String? get roomName => meta['room_name']?.toString();
  String? get donationId => meta['donation_id']?.toString();
  String? get interactionType => meta['interaction_type']?.toString();
  String? get contentTitle => meta['content_title']?.toString();
  String? get testimonyId => meta['testimony_id']?.toString();
  String? get testimonyTitle => meta['testimony_title']?.toString();
  String? get targetType => meta['target_type']?.toString();
}
