/// Church Model - Maps to backend Church entity
class ChurchModel {
  final String id;
  final int? code;
  final String title;
  final String? slug;
  final String status;
  final String lang;
  final String? description;
  final String? logoUrl;
  final String primaryColor;
  final String secondaryColor;
  final String? email;
  final String? phoneNumber1;
  final String? phoneNumber2;
  final String? phoneNumber3;
  final String? phoneNumber4;
  final String? website;
  final String? whatsappPhone;
  final String? docUrl;
  final String? tiktokUrl;
  final String? instagramUrl;
  final String? youtubeUrl;
  final String? facebookUrl;
  final String? city;
  final String? country;
  final double longitude;
  final double latitude;
  final int membersCount;
  final int adminsCount;
  final int profileViews;
  final int seats;
  final bool isPublic;
  final bool isVerified;
  final bool lookActuality;
  final bool isActiveSubscription;
  final String? parentId;
  final String? ownerId;
  final List<ChurchSummary> subChurches;
  final DateTime createdAt;
  final DateTime? updatedAt;

  ChurchModel({
    required this.id,
    this.code,
    required this.title,
    this.slug,
    this.status = 'PENDING',
    this.lang = 'fr',
    this.description,
    this.logoUrl,
    this.primaryColor = '#1A73E8',
    this.secondaryColor = '#FFFFFF',
    this.email,
    this.phoneNumber1,
    this.phoneNumber2,
    this.phoneNumber3,
    this.phoneNumber4,
    this.website,
    this.whatsappPhone,
    this.docUrl,
    this.tiktokUrl,
    this.instagramUrl,
    this.youtubeUrl,
    this.facebookUrl,
    this.city,
    this.country,
    this.longitude = 0.0,
    this.latitude = 0.0,
    this.membersCount = 0,
    this.adminsCount = 0,
    this.profileViews = 0,
    this.seats = 0,
    this.isPublic = true,
    this.isVerified = false,
    this.lookActuality = false,
    this.isActiveSubscription = true,
    this.parentId,
    this.ownerId,
    this.subChurches = const [],
    required this.createdAt,
    this.updatedAt,
  });

  factory ChurchModel.fromJson(Map<String, dynamic> json) {
    return ChurchModel(
      id: json['id']?.toString() ?? '',
      code: json['code'],
      title: json['title'] ?? '',
      slug: json['slug'],
      status: json['status'] ?? 'PENDING',
      lang: json['lang'] ?? 'fr',
      description: json['description'],
      logoUrl: json['logo_url'],
      primaryColor: json['primary_color'] ?? '#1A73E8',
      secondaryColor: json['secondary_color'] ?? '#FFFFFF',
      email: json['email'],
      phoneNumber1: json['phone_number_1'],
      phoneNumber2: json['phone_number_2'],
      phoneNumber3: json['phone_number_3'],
      phoneNumber4: json['phone_number_4'],
      website: json['website'],
      whatsappPhone: json['whatsapp_phone'],
      docUrl: json['doc_url'],
      tiktokUrl: json['tiktok_url'],
      instagramUrl: json['instagram_url'],
      youtubeUrl: json['youtube_url'],
      facebookUrl: json['facebook_url'],
      city: json['city'],
      country: json['country'],
      longitude: (json['longitude'] ?? 0.0).toDouble(),
      latitude: (json['latitude'] ?? 0.0).toDouble(),
      membersCount: json['members_count'] ?? 0,
      adminsCount: json['admins_count'] ?? 0,
      profileViews: json['profile_views'] ?? 0,
      seats: json['seats'] ?? 0,
      isPublic: json['is_public'] ?? true,
      isVerified: json['is_verified'] ?? false,
      lookActuality: json['look_actuality'] ?? false,
      isActiveSubscription: json['is_active_subscription'] ?? true,
      parentId: json['parent']?.toString(),
      ownerId: json['owner']?.toString(),
      subChurches: json['sub_churches'] != null
          ? (json['sub_churches'] as List)
              .map((e) => ChurchSummary.fromJson(e))
              .toList()
          : [],
      createdAt: DateTime.parse(
          json['created_at'] ?? DateTime.now().toIso8601String()),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'logo_url': logoUrl,
      'primary_color': primaryColor,
      'secondary_color': secondaryColor,
      'phone_number_1': phoneNumber1,
      'phone_number_2': phoneNumber2,
      'phone_number_3': phoneNumber3,
      'phone_number_4': phoneNumber4,
      'city': city,
      'country': country,
      'lang': lang,
      'seats': seats,
      'is_public': isPublic,
    };
  }

  /// Get first available phone number
  String? get phoneNumber {
    for (final n in [phoneNumber1, phoneNumber2, phoneNumber3, phoneNumber4]) {
      if (n != null && n.isNotEmpty) return n;
    }
    return null;
  }

  /// Get all phone numbers
  List<String> get phoneNumbers {
    return [phoneNumber1, phoneNumber2, phoneNumber3, phoneNumber4]
        .where((n) => n != null && n.isNotEmpty)
        .cast<String>()
        .toList();
  }

  ChurchModel copyWith({
    String? title,
    String? description,
    String? logoUrl,
    String? primaryColor,
    String? secondaryColor,
    String? city,
    String? country,
    int? membersCount,
  }) {
    return ChurchModel(
      id: id,
      code: code,
      title: title ?? this.title,
      slug: slug,
      status: status,
      lang: lang,
      description: description ?? this.description,
      logoUrl: logoUrl ?? this.logoUrl,
      primaryColor: primaryColor ?? this.primaryColor,
      secondaryColor: secondaryColor ?? this.secondaryColor,
      email: email,
      phoneNumber1: phoneNumber1,
      phoneNumber2: phoneNumber2,
      phoneNumber3: phoneNumber3,
      phoneNumber4: phoneNumber4,
      website: website,
      whatsappPhone: whatsappPhone,
      docUrl: docUrl,
      tiktokUrl: tiktokUrl,
      instagramUrl: instagramUrl,
      youtubeUrl: youtubeUrl,
      facebookUrl: facebookUrl,
      city: city ?? this.city,
      country: country ?? this.country,
      longitude: longitude,
      latitude: latitude,
      membersCount: membersCount ?? this.membersCount,
      adminsCount: adminsCount,
      profileViews: profileViews,
      seats: seats,
      isPublic: isPublic,
      isVerified: isVerified,
      lookActuality: lookActuality,
      isActiveSubscription: isActiveSubscription,
      parentId: parentId,
      ownerId: ownerId,
      subChurches: subChurches,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

/// Lightweight church summary for sub-churches
class ChurchSummary {
  final String id;
  final String title;
  final String? slug;
  final String? status;
  final int? code;
  final String? logoUrl;
  final String? phoneNumber;
  final bool isVerified;

  ChurchSummary({
    required this.id,
    required this.title,
    this.slug,
    this.status,
    this.code,
    this.logoUrl,
    this.phoneNumber,
    this.isVerified = false,
  });

  factory ChurchSummary.fromJson(Map<String, dynamic> json) {
    return ChurchSummary(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      slug: json['slug'],
      status: json['status'],
      code: json['code'],
      logoUrl: json['logo_url'],
      phoneNumber: json['phone_number'],
      isVerified: json['is_verified'] ?? false,
    );
  }
}
