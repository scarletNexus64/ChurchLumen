/// Programme Model
class ProgrammeModel {
  final String id;
  final String? churchId;
  final String? churchTitle;
  final String title;
  final String description;
  final String? coverImageUrl;
  final DateTime? startDate;
  final DateTime? endDate;
  final String status; // DRAFT, PUBLISHED, ARCHIVED, CANCELLED
  final bool isPublic;
  final int? durationInDays;
  final int eventCount;
  final bool isActive;
  final String? createdById;
  final String? createdByName;
  final DateTime createdAt;
  final DateTime? updatedAt;

  ProgrammeModel({
    required this.id,
    this.churchId,
    this.churchTitle,
    required this.title,
    this.description = '',
    this.coverImageUrl,
    this.startDate,
    this.endDate,
    this.status = 'DRAFT',
    this.isPublic = true,
    this.durationInDays,
    this.eventCount = 0,
    this.isActive = false,
    this.createdById,
    this.createdByName,
    required this.createdAt,
    this.updatedAt,
  });

  factory ProgrammeModel.fromJson(Map<String, dynamic> json) {
    // Church can be an object or a string
    String? churchId;
    String? churchTitle;
    if (json['church'] is Map) {
      churchId = json['church']['id']?.toString();
      churchTitle = json['church']['title'];
    } else {
      churchId = json['church']?.toString();
    }

    String? createdById;
    String? createdByName;
    if (json['created_by'] is Map) {
      createdById = json['created_by']['id']?.toString();
      createdByName = json['created_by']['name'];
    } else {
      createdById = json['created_by']?.toString();
    }

    return ProgrammeModel(
      id: json['id']?.toString() ?? '',
      churchId: churchId,
      churchTitle: churchTitle,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      coverImageUrl: json['cover_image_url'],
      startDate: json['start_date'] != null
          ? DateTime.parse(json['start_date'])
          : null,
      endDate: json['end_date'] != null
          ? DateTime.parse(json['end_date'])
          : null,
      status: json['status'] ?? 'DRAFT',
      isPublic: json['is_public'] ?? true,
      durationInDays: json['duration_in_days'],
      eventCount: json['event_count'] ?? 0,
      isActive: json['is_active'] ?? false,
      createdById: createdById,
      createdByName: createdByName,
      createdAt: DateTime.parse(
          json['created_at'] ?? DateTime.now().toIso8601String()),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'title': title,
      'description': description,
      'cover_image_url': coverImageUrl,
      'start_date': startDate?.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'status': status,
      'is_public': isPublic,
    };
  }
}
