import 'package:get/get.dart';
import '../services/api_service.dart';
import '../api/api_endpoints.dart';
import '../models/donation_model.dart';

/// Repository pour les dons
class DonationRepository {
  final ApiService _api = Get.find<ApiService>();

  /// Faire un don
  Future<Map<String, dynamic>> makeDonation(String churchId, Map<String, dynamic> data) async {
    final response = await _api.post(
      ApiEndpoints.makeDonation(churchId),
      data: data,
    );
    return response.data;
  }

  /// Lister mes dons
  Future<List<DonationModel>> getMyDonations() async {
    final response = await _api.get(ApiEndpoints.myDonations);
    final data = response.data;
    if (data is List) {
      return data.map((e) => DonationModel.fromJson(e)).toList();
    }
    if (data is Map && data['results'] != null) {
      return (data['results'] as List)
          .map((e) => DonationModel.fromJson(e))
          .toList();
    }
    return [];
  }

  /// Lister les dons d'une église
  Future<List<DonationModel>> getChurchDonations(String churchId) async {
    final response = await _api.get(ApiEndpoints.churchDonations(churchId));
    final data = response.data;
    if (data is List) {
      return data.map((e) => DonationModel.fromJson(e)).toList();
    }
    if (data is Map && data['results'] != null) {
      return (data['results'] as List)
          .map((e) => DonationModel.fromJson(e))
          .toList();
    }
    return [];
  }

  /// Statistiques des dons d'une église
  Future<Map<String, dynamic>> getDonationStats(String churchId) async {
    final response = await _api.get(ApiEndpoints.donationStats(churchId));
    return response.data;
  }

  /// Lister les catégories de dons
  Future<List<DonationCategoryModel>> getDonationCategories() async {
    final response = await _api.get(ApiEndpoints.donationCategories);
    final data = response.data;
    if (data is List) {
      return data.map((e) => DonationCategoryModel.fromJson(e)).toList();
    }
    if (data is Map && data['results'] != null) {
      return (data['results'] as List)
          .map((e) => DonationCategoryModel.fromJson(e))
          .toList();
    }
    return [];
  }

  /// Commander un livre
  Future<Map<String, dynamic>> createBookOrder(String bookId, Map<String, dynamic> data) async {
    final response = await _api.post(
      ApiEndpoints.createBookOrder(bookId),
      data: data,
    );
    return response.data;
  }

  /// Mes commandes
  Future<List<Map<String, dynamic>>> getMyBookOrders() async {
    final response = await _api.get(ApiEndpoints.myBookOrders);
    final data = response.data;
    if (data is List) return data.cast<Map<String, dynamic>>();
    if (data is Map && data['results'] != null) {
      return (data['results'] as List).cast<Map<String, dynamic>>();
    }
    return [];
  }
}
