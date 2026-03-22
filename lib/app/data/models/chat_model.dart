/// Chat Room Model
class ChatRoomModel {
  final String id;
  final String churchId;
  final String? churchTitle;
  final String roomType;
  final String? roomTypeDisplay;
  final String? name;
  final String description;
  final String? avatarUrl;
  final bool onlyAdminsCanSend;
  final String? commissionId;
  final String? commissionName;
  final int membersCount;
  final List<ChatMember> membersList;
  final String? createdById;
  final String? createdByName;
  final List<ChatMessageModel> messages;
  final String? lastMessage;
  final DateTime createdAt;
  final DateTime? updatedAt;

  ChatRoomModel({
    required this.id,
    required this.churchId,
    this.churchTitle,
    required this.roomType,
    this.roomTypeDisplay,
    this.name,
    this.description = '',
    this.avatarUrl,
    this.onlyAdminsCanSend = false,
    this.commissionId,
    this.commissionName,
    this.membersCount = 0,
    this.membersList = const [],
    this.createdById,
    this.createdByName,
    this.messages = const [],
    this.lastMessage,
    required this.createdAt,
    this.updatedAt,
  });

  factory ChatRoomModel.fromJson(Map<String, dynamic> json) {
    return ChatRoomModel(
      id: json['id']?.toString() ?? '',
      churchId: json['church']?.toString() ?? '',
      churchTitle: json['church_title'],
      roomType: json['room_type'] ?? 'CHURCH',
      roomTypeDisplay: json['room_type_display'],
      name: json['name'],
      description: json['description']?.toString() ?? '',
      avatarUrl: json['avatar_url']?.toString(),
      onlyAdminsCanSend: json['only_admins_can_send'] == true,
      commissionId: json['commission'],
      commissionName: json['commission_name'],
      membersCount: json['members_count'] ?? 0,
      membersList: json['members_list'] != null
          ? (json['members_list'] as List)
              .map((e) => ChatMember.fromJson(e))
              .toList()
          : [],
      createdById: json['created_by']?.toString(),
      createdByName: json['created_by_name'],
      messages: json['messages'] != null
          ? (json['messages'] as List)
              .map((e) => ChatMessageModel.fromJson(e))
              .toList()
          : [],
      lastMessage: json['last_message']?.toString(),
      createdAt: DateTime.parse(
        json['created_at'] ?? DateTime.now().toIso8601String(),
      ),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }

  String get displayName => name ?? roomTypeDisplay ?? roomType;
}

/// Chat Message Model
class ChatMessageModel {
  final String id;
  final String? userId;
  final String? userName;
  final String message;
  final String? replyToId;
  final ChatReplyPreview? replyToPreview;
  final String? imageUrl;
  final String? audioUrl;
  final DateTime createdAt;
  final DateTime? editedAt;
  final bool isRead;
  final int readCount;

  ChatMessageModel({
    required this.id,
    this.userId,
    this.userName,
    required this.message,
    this.replyToId,
    this.replyToPreview,
    this.imageUrl,
    this.audioUrl,
    required this.createdAt,
    this.editedAt,
    this.isRead = false,
    this.readCount = 0,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString(),
      userName: json['user_name'],
      message: json['message'] ?? '',
      replyToId: json['reply_to']?.toString(),
      replyToPreview: json['reply_to_preview'] is Map<String, dynamic>
          ? ChatReplyPreview.fromJson(json['reply_to_preview'])
          : null,
      imageUrl: json['image_url'],
      audioUrl: json['audio_url'],
      createdAt: DateTime.parse(
        json['created_at'] ?? DateTime.now().toIso8601String(),
      ),
      editedAt: json['edited_at'] != null
          ? DateTime.tryParse(json['edited_at'].toString())
          : null,
      isRead: json['is_read'] == true,
      readCount: json['read_count'] is int
          ? json['read_count'] as int
          : int.tryParse(json['read_count']?.toString() ?? '') ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'reply_to': replyToId,
      'image_url': imageUrl,
      'audio_url': audioUrl,
    };
  }
}

class ChatReplyPreview {
  final String id;
  final String? userName;
  final String message;
  final String? imageUrl;
  final String? audioUrl;

  ChatReplyPreview({
    required this.id,
    this.userName,
    required this.message,
    this.imageUrl,
    this.audioUrl,
  });

  factory ChatReplyPreview.fromJson(Map<String, dynamic> json) {
    return ChatReplyPreview(
      id: json['id']?.toString() ?? '',
      userName: json['user_name']?.toString(),
      message: json['message']?.toString() ?? '',
      imageUrl: json['image_url']?.toString(),
      audioUrl: json['audio_url']?.toString(),
    );
  }
}

/// Chat Room Member
class ChatMember {
  final String id;
  final String name;
  final String? phoneNumber;
  final String? email;
  final String? pictureUrl;

  ChatMember({
    required this.id,
    required this.name,
    this.phoneNumber,
    this.email,
    this.pictureUrl,
  });

  factory ChatMember.fromJson(Map<String, dynamic> json) {
    return ChatMember(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      phoneNumber: json['phone_number'],
      email: json['email'],
      pictureUrl: json['picture_url'],
    );
  }
}
