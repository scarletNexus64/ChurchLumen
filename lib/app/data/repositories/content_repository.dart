import 'package:get/get.dart';
import '../services/api_service.dart';
import '../api/api_endpoints.dart';

/// Repository pour le contenu (articles, vidéos, audios, events, livres)
class ContentRepository {
  final ApiService _api = Get.find<ApiService>();

  /// Lister tout le contenu (paginé)
  Future<Map<String, dynamic>> listContents({int page = 1, String? type}) async {
    final Map<String, dynamic> params = {'page': page};
    if (type != null) params['type'] = type;

    final response = await _api.get(
      ApiEndpoints.listContents,
      queryParameters: params,
    );
    return response.data;
  }

  /// Détail du contenu
  Future<Map<String, dynamic>> getContentDetail(String contentId) async {
    final response = await _api.get(ApiEndpoints.contentDetail(contentId));
    return response.data;
  }

  /// Créer du contenu
  Future<Map<String, dynamic>> createContent(String churchId, Map<String, dynamic> data) async {
    final response = await _api.post(
      ApiEndpoints.createContent(churchId),
      data: data,
    );
    return response.data;
  }

  /// Mettre à jour du contenu
  Future<Map<String, dynamic>> updateContent(String contentId, Map<String, dynamic> data) async {
    final response = await _api.patch(
      ApiEndpoints.updateContent(contentId),
      data: data,
    );
    return response.data;
  }

  /// Supprimer du contenu
  Future<void> deleteContent(String contentId) async {
    await _api.delete(ApiEndpoints.deleteContent(contentId));
  }

  /// Toggle like
  Future<Map<String, dynamic>> toggleLike(String contentId) async {
    final response = await _api.post(ApiEndpoints.toggleLikeContent(contentId));
    return response.data;
  }

  /// Enregistrer une vue
  Future<void> viewContent(String contentId) async {
    await _api.post(ApiEndpoints.viewContent(contentId));
  }

  /// Lister les commentaires
  Future<Map<String, dynamic>> listComments(String contentId, {int page = 1}) async {
    final response = await _api.get(
      ApiEndpoints.listComments(contentId),
      queryParameters: {'page': page},
    );
    return response.data;
  }

  /// Ajouter un commentaire
  Future<Map<String, dynamic>> addComment(String contentId, String text) async {
    final response = await _api.post(
      ApiEndpoints.addComment(contentId),
      data: {'text': text},
    );
    return response.data;
  }

  /// Feed de l'église (contenu réservé aux membres)
  Future<Map<String, dynamic>> getChurchFeed(String churchId, {int page = 1}) async {
    final response = await _api.get(
      ApiEndpoints.churchFeed(churchId),
      queryParameters: {'page': page},
    );
    return response.data;
  }

  /// Feed public de l'église
  Future<Map<String, dynamic>> getPublicFeed(String churchId, {int page = 1}) async {
    final response = await _api.get(
      ApiEndpoints.publicFeed(churchId),
      queryParameters: {'page': page},
    );
    return response.data;
  }

  /// Contenu tendance
  Future<Map<String, dynamic>> getTrending(String churchId) async {
    final response = await _api.get(ApiEndpoints.trending(churchId));
    return response.data;
  }

  /// Recommandation pour l'utilisateur
  Future<Map<String, dynamic>> getRecommended(String churchId) async {
    final response = await _api.get(ApiEndpoints.recommended(churchId));
    return response.data;
  }

  /// Catégories
  Future<List<Map<String, dynamic>>> listCategories() async {
    final response = await _api.get(ApiEndpoints.listCategories);
    final data = response.data;
    if (data is List) return data.cast<Map<String, dynamic>>();
    if (data is Map && data['results'] != null) {
      return (data['results'] as List).cast<Map<String, dynamic>>();
    }
    return [];
  }

  /// Coming Soon
  Future<Map<String, dynamic>> getComingSoon(String churchId) async {
    final response = await _api.get(ApiEndpoints.comingSoon(churchId));
    return response.data;
  }
}
