/// Chat Room Model
class ChatRoomModel {
  final int id;
  final int churchId;
  final String? churchTitle;
  final String roomType;
  final String? roomTypeDisplay;
  final String? name;
  final int? commissionId;
  final String? commissionName;
  final int membersCount;
  final List<ChatMember> membersList;
  final int? createdById;
  final String? createdByName;
  final List<ChatMessageModel> messages;
  final DateTime createdAt;
  final DateTime? updatedAt;

  ChatRoomModel({
    required this.id,
    required this.churchId,
    this.churchTitle,
    required this.roomType,
    this.roomTypeDisplay,
    this.name,
    this.commissionId,
    this.commissionName,
    this.membersCount = 0,
    this.membersList = const [],
    this.createdById,
    this.createdByName,
    this.messages = const [],
    required this.createdAt,
    this.updatedAt,
  });

  factory ChatRoomModel.fromJson(Map<String, dynamic> json) {
    return ChatRoomModel(
      id: json['id'] ?? 0,
      churchId: json['church'] ?? 0,
      churchTitle: json['church_title'],
      roomType: json['room_type'] ?? 'CHURCH',
      roomTypeDisplay: json['room_type_display'],
      name: json['name'],
      commissionId: json['commission'],
      commissionName: json['commission_name'],
      membersCount: json['members_count'] ?? 0,
      membersList: json['members_list'] != null
          ? (json['members_list'] as List)
              .map((e) => ChatMember.fromJson(e))
              .toList()
          : [],
      createdById: json['created_by'],
      createdByName: json['created_by_name'],
      messages: json['messages'] != null
          ? (json['messages'] as List)
              .map((e) => ChatMessageModel.fromJson(e))
              .toList()
          : [],
      createdAt: DateTime.parse(
          json['created_at'] ?? DateTime.now().toIso8601String()),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }

  String get displayName => name ?? roomTypeDisplay ?? roomType;
}

/// Chat Message Model
class ChatMessageModel {
  final int id;
  final String? userId;
  final String? userName;
  final String message;
  final String? imageUrl;
  final String? audioUrl;
  final DateTime createdAt;

  ChatMessageModel({
    required this.id,
    this.userId,
    this.userName,
    required this.message,
    this.imageUrl,
    this.audioUrl,
    required this.createdAt,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json['id'] ?? 0,
      userId: json['user_id']?.toString(),
      userName: json['user_name'],
      message: json['message'] ?? '',
      imageUrl: json['image_url'],
      audioUrl: json['audio_url'],
      createdAt: DateTime.parse(
          json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'image_url': imageUrl,
      'audio_url': audioUrl,
    };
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
