import 'package:get/get.dart';
import '../services/api_service.dart';
import '../api/api_endpoints.dart';
import '../models/church_model.dart';
import '../models/user_model.dart';

/// Repository pour la gestion des églises
class ChurchRepository {
  final ApiService _api = Get.find<ApiService>();

  /// Récupérer le détail d'une église
  Future<ChurchModel> getChurchDetail(String churchId) async {
    final response = await _api.get(ApiEndpoints.churchDetail(churchId));
    return ChurchModel.fromJson(response.data);
  }

  /// Créer une nouvelle église
  Future<ChurchModel> createChurch(Map<String, dynamic> data) async {
    final response = await _api.post(ApiEndpoints.createChurch, data: data);
    return ChurchModel.fromJson(response.data);
  }

  /// Lister mes églises
  Future<List<ChurchModel>> getMyChurches() async {
    final response = await _api.get(ApiEndpoints.myChurches);
    final data = response.data;
    if (data is List) {
      return data.map((e) => ChurchModel.fromJson(e)).toList();
    }
    // Paginated response
    if (data is Map && data['results'] != null) {
      return (data['results'] as List)
          .map((e) => ChurchModel.fromJson(e))
          .toList();
    }
    return [];
  }

  /// Rejoindre une église par son code
  Future<Map<String, dynamic>> joinChurch(int churchCode) async {
    final response = await _api.post(ApiEndpoints.joinChurch(churchCode));
    return response.data;
  }

  /// Quitter une église
  Future<void> leaveChurch(String churchId) async {
    await _api.post(ApiEndpoints.leaveChurch(churchId));
  }

  /// Lister les membres d'une église
  Future<List<UserModel>> getChurchMembers(
    String churchId, {
    String? search,
  }) async {
    final Map<String, dynamic> params = {};
    if (search != null && search.trim().isNotEmpty) {
      params['search'] = search.trim();
    }

    final response = await _api.get(
      ApiEndpoints.churchMembers(churchId),
      queryParameters: params,
    );
    final data = response.data;
    if (data is List) {
      return data.map((e) => UserModel.fromJson(e)).toList();
    }
    if (data is Map && data['results'] != null) {
      return (data['results'] as List)
          .map((e) => UserModel.fromJson(e))
          .toList();
    }
    return [];
  }

  /// Mettre à jour une église (par le owner)
  Future<ChurchModel> updateChurch(
    String churchId,
    Map<String, dynamic> data,
  ) async {
    final response = await _api.patch(
      ApiEndpoints.updateChurchByOwner(churchId),
      data: data,
    );
    return ChurchModel.fromJson(response.data);
  }

  /// Lister les sous-églises
  Future<List<ChurchModel>> getSubChurches(String churchId) async {
    final response = await _api.get(ApiEndpoints.subChurches(churchId));
    final data = response.data;
    if (data is List) {
      return data.map((e) => ChurchModel.fromJson(e)).toList();
    }
    return [];
  }

  /// Ajouter un admin à l'église
  Future<Map<String, dynamic>> addChurchAdmin(
    String churchId,
    Map<String, dynamic> data,
  ) async {
    final response = await _api.post(
      ApiEndpoints.addChurchAdmin(churchId),
      data: data,
    );
    return response.data;
  }
}
