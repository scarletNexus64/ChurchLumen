/// Testimony Model
class TestimonyModel {
  final String id;
  final String? churchId;
  final String? churchTitle;
  final String? userId;
  final String? userName;
  final String? userPicture;
  final String type; // TEXT, AUDIO
  final String title;
  final String? textContent;
  final String? audioUrl;
  final int? duration;
  final String status; // PENDING, APPROVED, REJECTED
  final bool isPublic;
  final int viewsCount;
  final int likesCount;
  final bool userLiked;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? approvedAt;
  final String? approvedBy;
  final String? approvedByName;
  final String? rejectionReason;

  TestimonyModel({
    required this.id,
    this.churchId,
    this.churchTitle,
    this.userId,
    this.userName,
    this.userPicture,
    required this.type,
    required this.title,
    this.textContent,
    this.audioUrl,
    this.duration,
    this.status = 'PENDING',
    this.isPublic = true,
    this.viewsCount = 0,
    this.likesCount = 0,
    this.userLiked = false,
    required this.createdAt,
    this.updatedAt,
    this.approvedAt,
    this.approvedBy,
    this.approvedByName,
    this.rejectionReason,
  });

  factory TestimonyModel.fromJson(Map<String, dynamic> json) {
    return TestimonyModel(
      id: json['id']?.toString() ?? '',
      churchId: json['church']?.toString(),
      churchTitle: json['church_title'],
      userId: json['user']?.toString(),
      userName: json['user_name'],
      userPicture: json['user_picture'],
      type: json['type'] ?? 'TEXT',
      title: json['title'] ?? '',
      textContent: json['text_content'],
      audioUrl: json['audio_url'],
      duration: json['duration'],
      status: json['status'] ?? 'PENDING',
      isPublic: json['is_public'] ?? true,
      viewsCount: json['views_count'] ?? 0,
      likesCount: json['likes_count'] ?? 0,
      userLiked: json['user_liked'] == true,
      createdAt: DateTime.parse(
          json['created_at'] ?? DateTime.now().toIso8601String()),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
      approvedAt: json['approved_at'] != null
          ? DateTime.parse(json['approved_at'])
          : null,
      approvedBy: json['approved_by']?.toString(),
      approvedByName: json['approved_by_name'],
      rejectionReason: json['rejection_reason'],
    );
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'type': type,
      'title': title,
      'text_content': textContent,
      'audio_url': audioUrl,
      'duration': duration,
      'is_public': isPublic,
    };
  }

  bool get isPending => status == 'PENDING';
  bool get isApproved => status == 'APPROVED';
  bool get isRejected => status == 'REJECTED';

  TestimonyModel copyWith({
    int? likesCount,
    bool? userLiked,
  }) {
    return TestimonyModel(
      id: id,
      churchId: churchId,
      churchTitle: churchTitle,
      userId: userId,
      userName: userName,
      userPicture: userPicture,
      type: type,
      title: title,
      textContent: textContent,
      audioUrl: audioUrl,
      duration: duration,
      status: status,
      isPublic: isPublic,
      viewsCount: viewsCount,
      likesCount: likesCount ?? this.likesCount,
      userLiked: userLiked ?? this.userLiked,
      createdAt: createdAt,
      updatedAt: updatedAt,
      approvedAt: approvedAt,
      approvedBy: approvedBy,
      approvedByName: approvedByName,
      rejectionReason: rejectionReason,
    );
  }
}
