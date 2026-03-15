/// Subscription Plan Model
class SubscriptionPlanModel {
  final String id;
  final String name;
  final String displayName;
  final double price;
  final String currency;
  final int durationDays;
  final int? maxMembers;
  final int? maxContents;
  final int? maxStorageGb;
  final bool hasChat;
  final bool hasProgrammes;
  final bool hasAnalytics;
  final bool hasCustomBranding;
  final String description;
  final List<dynamic> features;
  final bool isActive;
  final int order;

  SubscriptionPlanModel({
    required this.id,
    required this.name,
    required this.displayName,
    this.price = 0,
    this.currency = 'XAF',
    this.durationDays = 30,
    this.maxMembers,
    this.maxContents,
    this.maxStorageGb,
    this.hasChat = true,
    this.hasProgrammes = true,
    this.hasAnalytics = false,
    this.hasCustomBranding = false,
    this.description = '',
    this.features = const [],
    this.isActive = true,
    this.order = 0,
  });

  factory SubscriptionPlanModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlanModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      displayName: json['display_name'] ?? '',
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0.0,
      currency: json['currency'] ?? 'XAF',
      durationDays: json['duration_days'] ?? 30,
      maxMembers: json['max_members'],
      maxContents: json['max_contents'],
      maxStorageGb: json['max_storage_gb'],
      hasChat: json['has_chat'] ?? true,
      hasProgrammes: json['has_programmes'] ?? true,
      hasAnalytics: json['has_analytics'] ?? false,
      hasCustomBranding: json['has_custom_branding'] ?? false,
      description: json['description'] ?? '',
      features: json['features'] ?? [],
      isActive: json['is_active'] ?? true,
      order: json['order'] ?? 0,
    );
  }

  bool get isFree => price == 0;
  String get priceDisplay => isFree ? 'Gratuit' : '${price.toInt()} $currency/mois';
}

/// Subscription Model
class SubscriptionModel {
  final String id;
  final Map<String, dynamic>? church;
  final String plan;
  final String? subscriptionPlanId;
  final SubscriptionPlanModel? subscriptionPlanDetails;
  final String? planName;
  final double? planPrice;
  final DateTime startedAt;
  final DateTime? expiresAt;
  final bool isActive;
  final String? gateway;

  SubscriptionModel({
    required this.id,
    this.church,
    this.plan = 'FREE',
    this.subscriptionPlanId,
    this.subscriptionPlanDetails,
    this.planName,
    this.planPrice,
    required this.startedAt,
    this.expiresAt,
    this.isActive = true,
    this.gateway,
  });

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionModel(
      id: json['id']?.toString() ?? '',
      church: json['church'],
      plan: json['plan'] ?? 'FREE',
      subscriptionPlanId: json['subscription_plan']?.toString(),
      subscriptionPlanDetails: json['subscription_plan_details'] != null
          ? SubscriptionPlanModel.fromJson(json['subscription_plan_details'])
          : null,
      planName: json['plan_name'],
      planPrice: json['plan_price'] != null
          ? (json['plan_price']).toDouble()
          : null,
      startedAt: DateTime.parse(
          json['started_at'] ?? DateTime.now().toIso8601String()),
      expiresAt: json['expires_at'] != null
          ? DateTime.parse(json['expires_at'])
          : null,
      isActive: json['is_active'] ?? true,
      gateway: json['gateway'],
    );
  }

  bool get isExpired {
    if (expiresAt == null) return false;
    return DateTime.now().isAfter(expiresAt!);
  }
}
