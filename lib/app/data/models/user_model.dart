/// User Model - Maps to backend User entity
import 'notification_preferences_model.dart';

class UserModel {
  final String id;
  final String name;
  final String phoneNumber;
  final String? pictureUrl;
  final String role;
  final String? email;
  final String? city;
  final String? country;
  final String? address;
  final double longitude;
  final double latitude;
  final ChurchMini? currentChurch;
  final List<ChurchRole> churchRoles;
  final NotificationPreferencesModel notificationPreferences;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.id,
    required this.name,
    required this.phoneNumber,
    this.pictureUrl,
    this.role = 'USER',
    this.email,
    this.city,
    this.country,
    this.address,
    this.longitude = 0.0,
    this.latitude = 0.0,
    this.currentChurch,
    this.churchRoles = const [],
    this.notificationPreferences = const NotificationPreferencesModel(),
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      pictureUrl: json['picture_url'],
      role: json['role'] ?? 'USER',
      email: json['email'],
      city: json['city'],
      country: json['country'],
      address: json['address'],
      longitude: (json['longitude'] ?? 0.0).toDouble(),
      latitude: (json['latitude'] ?? 0.0).toDouble(),
      currentChurch: json['current_church'] != null
          ? (json['current_church'] is Map
              ? ChurchMini.fromJson(json['current_church'])
              : ChurchMini(
                  id: json['current_church'].toString(),
                  title: 'Mon Église',
                ))
          : null,
      churchRoles: json['church_roles'] != null
          ? (json['church_roles'] as List)
              .map((e) => ChurchRole.fromJson(e))
              .toList()
          : [],
      notificationPreferences: NotificationPreferencesModel.fromJson(
        json['notification_preferences'] is Map<String, dynamic>
            ? json['notification_preferences'] as Map<String, dynamic>
            : json['notification_preferences'] is Map
                ? Map<String, dynamic>.from(json['notification_preferences'])
                : null,
      ),
      isActive: json['is_active'] ?? true,
      createdAt: DateTime.parse(
        json['created_at'] ?? DateTime.now().toIso8601String(),
      ),
      updatedAt: DateTime.parse(
        json['updated_at'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone_number': phoneNumber,
      'picture_url': pictureUrl,
      'role': role,
      'email': email,
      'city': city,
      'country': country,
      'address': address,
      'longitude': longitude,
      'latitude': latitude,
      'current_church': currentChurch?.toJson(),
      'church_roles': churchRoles
          .map(
            (r) => {
              'church': r.church.toJson(),
              'role': r.role,
              'created_at': r.createdAt.toIso8601String(),
            },
          )
          .toList(),
      'notification_preferences': notificationPreferences.toJson(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  bool get isSuperAdmin => role == 'SADMIN';
  bool get isOwner => churchRoles.any((r) => r.role == 'OWNER');
  bool get isAdmin =>
      churchRoles.any((r) => r.role == 'ADMIN' || r.role == 'OWNER');

  UserModel copyWith({
    String? name,
    String? pictureUrl,
    String? email,
    String? city,
    String? country,
    String? address,
    ChurchMini? currentChurch,
    NotificationPreferencesModel? notificationPreferences,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      phoneNumber: phoneNumber,
      pictureUrl: pictureUrl ?? this.pictureUrl,
      role: role,
      email: email ?? this.email,
      city: city ?? this.city,
      country: country ?? this.country,
      address: address ?? this.address,
      longitude: longitude,
      latitude: latitude,
      currentChurch: currentChurch ?? this.currentChurch,
      churchRoles: churchRoles,
      notificationPreferences:
          notificationPreferences ?? this.notificationPreferences,
      isActive: isActive,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

/// Lightweight church reference embedded in User
class ChurchMini {
  final String id;
  final String title;
  final int? code;
  final String? city;
  final String? country;
  final String? status;

  ChurchMini({
    required this.id,
    required this.title,
    this.code,
    this.city,
    this.country,
    this.status,
  });

  factory ChurchMini.fromJson(Map<String, dynamic> json) {
    return ChurchMini(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      code: json['code'],
      city: json['city'],
      country: json['country'],
      status: json['status'],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'code': code,
        'city': city,
        'country': country,
        'status': status,
      };
}

/// Church role for a user
class ChurchRole {
  final ChurchMini church;
  final String role;
  final DateTime createdAt;

  ChurchRole({
    required this.church,
    required this.role,
    required this.createdAt,
  });

  factory ChurchRole.fromJson(Map<String, dynamic> json) {
    return ChurchRole(
      church: ChurchMini.fromJson(json['church'] ?? {}),
      role: json['role'] ?? 'MEMBER',
      createdAt: DateTime.parse(
        json['created_at'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }
}
