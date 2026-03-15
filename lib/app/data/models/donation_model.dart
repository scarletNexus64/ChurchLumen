/// Donation Model
class DonationModel {
  final String id;
  final DonationUser user;
  final DonationChurch church;
  final DonationCategoryInfo? category;
  final double amount;
  final String currency;
  final String gateway;
  final String? gatewayTransactionId;
  final String? message;
  final Map<String, dynamic> metadata;
  final bool withdrawed;
  final DateTime? createdAt;

  DonationModel({
    required this.id,
    required this.user,
    required this.church,
    this.category,
    required this.amount,
    this.currency = 'XAF',
    this.gateway = 'CASH',
    this.gatewayTransactionId,
    this.message,
    this.metadata = const {},
    this.withdrawed = false,
    this.createdAt,
  });

  factory DonationModel.fromJson(Map<String, dynamic> json) {
    return DonationModel(
      id: json['id']?.toString() ?? '',
      user: DonationUser.fromJson(json['user'] ?? {}),
      church: DonationChurch.fromJson(json['church'] ?? {}),
      category: json['category'] != null
          ? DonationCategoryInfo.fromJson(json['category'])
          : null,
      amount: (json['amount'] ?? 0).toDouble(),
      currency: json['currency'] ?? 'XAF',
      gateway: json['gateway'] ?? 'CASH',
      gatewayTransactionId: json['gateway_transaction_id'],
      message: json['message'],
      metadata: json['metadata'] ?? {},
      withdrawed: json['withdrawed'] ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
    );
  }
}

class DonationUser {
  final String id;
  final String phoneNumber;
  final String name;

  DonationUser({
    required this.id,
    required this.phoneNumber,
    required this.name,
  });

  factory DonationUser.fromJson(Map<String, dynamic> json) {
    return DonationUser(
      id: json['id']?.toString() ?? '',
      phoneNumber: json['phone_number'] ?? '',
      name: json['name'] ?? '',
    );
  }
}

class DonationChurch {
  final String id;
  final String title;
  final int? code;

  DonationChurch({required this.id, required this.title, this.code});

  factory DonationChurch.fromJson(Map<String, dynamic> json) {
    return DonationChurch(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      code: json['code'],
    );
  }
}

class DonationCategoryInfo {
  final String id;
  final String name;

  DonationCategoryInfo({required this.id, required this.name});

  factory DonationCategoryInfo.fromJson(Map<String, dynamic> json) {
    return DonationCategoryInfo(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
    );
  }
}

/// Donation Category
class DonationCategoryModel {
  final String id;
  final String name;
  final String description;

  DonationCategoryModel({
    required this.id,
    required this.name,
    this.description = '',
  });

  factory DonationCategoryModel.fromJson(Map<String, dynamic> json) {
    return DonationCategoryModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
    );
  }
}
