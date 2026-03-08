/// Commission Model
class CommissionModel {
  final String id;
  final String name;
  final String engName;
  final String? logo;
  final String description;

  CommissionModel({
    required this.id,
    required this.name,
    this.engName = '',
    this.logo,
    this.description = '',
  });

  factory CommissionModel.fromJson(Map<String, dynamic> json) {
    return CommissionModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      engName: json['eng_name'] ?? '',
      logo: json['logo'],
      description: json['description'] ?? '',
    );
  }
}

/// Church Commission (membership)
class ChurchCommissionModel {
  final String id;
  final String? churchId;
  final CommissionInfo commission;
  final CommissionMemberInfo user;
  final String role;

  ChurchCommissionModel({
    required this.id,
    this.churchId,
    required this.commission,
    required this.user,
    this.role = 'MEMBER',
  });

  factory ChurchCommissionModel.fromJson(Map<String, dynamic> json) {
    return ChurchCommissionModel(
      id: json['id']?.toString() ?? '',
      churchId: json['church']?.toString(),
      commission: CommissionInfo.fromJson(json['commission'] ?? {}),
      user: CommissionMemberInfo.fromJson(json['user'] ?? {}),
      role: json['role'] ?? 'MEMBER',
    );
  }
}

class CommissionInfo {
  final String id;
  final String name;
  final String? engName;
  final String? logo;

  CommissionInfo({required this.id, required this.name, this.engName, this.logo});

  factory CommissionInfo.fromJson(Map<String, dynamic> json) {
    return CommissionInfo(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      engName: json['eng_name'],
      logo: json['logo'],
    );
  }
}

class CommissionMemberInfo {
  final String id;
  final String name;
  final String phoneNumber;
  final String? pictureUrl;

  CommissionMemberInfo({
    required this.id,
    required this.name,
    required this.phoneNumber,
    this.pictureUrl,
  });

  factory CommissionMemberInfo.fromJson(Map<String, dynamic> json) {
    return CommissionMemberInfo(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      pictureUrl: json['picture_url'],
    );
  }
}
