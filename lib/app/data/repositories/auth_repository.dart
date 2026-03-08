import 'package:get/get.dart';
import '../services/api_service.dart';
import '../api/api_endpoints.dart';
import '../models/user_model.dart';

/// Repository pour l'authentification et la gestion utilisateur
class AuthRepository {
  final ApiService _api = Get.find<ApiService>();

  /// Envoyer un OTP via WhatsApp
  Future<Map<String, dynamic>> sendOtp(String phone) async {
    final response = await _api.post(
      ApiEndpoints.sendOtp,
      data: {'phone': phone},
    );
    return response.data;
  }

  /// Vérifier l'OTP et obtenir les tokens JWT
  Future<Map<String, dynamic>> verifyOtp(String phone, String code) async {
    final response = await _api.post(
      ApiEndpoints.verifyOtp,
      data: {'phone': phone, 'code': code},
    );
    return response.data;
  }

  /// Récupérer le profil de l'utilisateur connecté
  Future<UserModel> getCurrentUser() async {
    final response = await _api.get(ApiEndpoints.currentUser);
    return UserModel.fromJson(response.data);
  }

  /// Mettre à jour le profil utilisateur
  Future<UserModel> updateProfile(Map<String, dynamic> data) async {
    final response = await _api.patch(ApiEndpoints.updateSelf, data: data);
    return UserModel.fromJson(response.data);
  }

  /// Supprimer le compte utilisateur
  Future<void> deleteAccount() async {
    await _api.delete(ApiEndpoints.deleteSelf);
  }
}
