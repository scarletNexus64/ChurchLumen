import 'package:get/get.dart';
import 'package:dio/dio.dart' as dio;
import '../services/api_service.dart';
import '../api/api_endpoints.dart';
import '../models/notification_preferences_model.dart';
import '../models/user_model.dart';

/// Repository pour l'authentification et la gestion utilisateur
class AuthRepository {
  final ApiService _api = Get.find<ApiService>();

  /// Envoyer un OTP via WhatsApp et, si fourni, par email
  Future<Map<String, dynamic>> sendOtp(String phone, {String? email}) async {
    final response = await _api.post(
      ApiEndpoints.sendOtp,
      data: {
        'phone': phone,
        if (email != null && email.isNotEmpty) 'email': email,
      },
    );
    return response.data;
  }

  /// Vérifier l'OTP et obtenir les tokens JWT
  Future<Map<String, dynamic>> verifyOtp(
    String phone,
    String code, {
    String? email,
  }) async {
    final response = await _api.post(
      ApiEndpoints.verifyOtp,
      data: {
        'phone': phone,
        'code': code,
        if (email != null && email.isNotEmpty) 'email': email,
      },
    );
    return response.data;
  }

  /// Récupérer le profil de l'utilisateur connecté
  Future<UserModel> getCurrentUser() async {
    final response = await _api.get(ApiEndpoints.currentUser);
    return UserModel.fromJson(response.data);
  }

  /// Récupérer un utilisateur par son ID
  Future<UserModel> getUserById(String userId) async {
    final response = await _api.get(ApiEndpoints.userDetail(userId));
    return UserModel.fromJson(response.data);
  }

  /// Mettre à jour le profil utilisateur
  Future<UserModel> updateProfile(dynamic data) async {
    final response = await _api.patch(
      ApiEndpoints.updateSelf,
      data: data,
      options: data is dio.FormData
          ? dio.Options(contentType: 'multipart/form-data')
          : null,
    );
    return UserModel.fromJson(response.data);
  }

  /// Supprimer le compte utilisateur
  Future<void> deleteAccount() async {
    await _api.delete(ApiEndpoints.deleteSelf);
  }

  Future<NotificationPreferencesModel> getNotificationPreferences() async {
    final response = await _api.get(ApiEndpoints.notificationPreferences);
    return NotificationPreferencesModel.fromJson(
      response.data is Map<String, dynamic>
          ? response.data as Map<String, dynamic>
          : null,
    );
  }

  Future<NotificationPreferencesModel> updateNotificationPreferences(
    Map<String, dynamic> data,
  ) async {
    final response = await _api.patch(
      ApiEndpoints.notificationPreferences,
      data: data,
    );
    return NotificationPreferencesModel.fromJson(
      response.data is Map<String, dynamic>
          ? response.data as Map<String, dynamic>
          : null,
    );
  }
}
