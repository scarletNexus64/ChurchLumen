import 'package:get/get.dart';
import 'package:dio/dio.dart' as dio;
import '../services/api_service.dart';
import '../api/api_endpoints.dart';

/// Repository pour le contenu (articles, vidéos, audios, events, livres)
class ContentRepository {
  final ApiService _api = Get.find<ApiService>();

  Map<String, dynamic> _asPaginatedMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is List) return {'results': data};
    return {'results': <dynamic>[]};
  }

  /// Lister tout le contenu (paginé)
  Future<Map<String, dynamic>> listContents({
    int page = 1,
    String? type,
    String? churchId,
    String? search,
    String? categoryId,
    String? ordering,
    bool? published,
  }) async {
    final Map<String, dynamic> params = {'page': page};
    if (type != null) params['type'] = type;
    if (churchId != null && churchId.isNotEmpty) params['church_id'] = churchId;
    if (search != null && search.trim().isNotEmpty) {
      params['search'] = search.trim();
    }
    if (categoryId != null && categoryId.isNotEmpty) {
      params['category_id'] = categoryId;
    }
    if (ordering != null && ordering.isNotEmpty) {
      params['ordering'] = ordering;
    }
    if (published != null) {
      params['published'] = published;
    }

    final response = await _api.get(
      ApiEndpoints.listContents,
      queryParameters: params,
    );
    return _asPaginatedMap(response.data);
  }

  /// Détail du contenu
  Future<Map<String, dynamic>> getContentDetail(String contentId) async {
    final response = await _api.get(ApiEndpoints.contentDetail(contentId));
    return response.data;
  }

  /// Créer du contenu
  Future<Map<String, dynamic>> createContent(
    String churchId,
    dynamic data,
  ) async {
    final response = await _api.post(
      ApiEndpoints.createContent(churchId),
      data: data,
      options: data is dio.FormData
          ? dio.Options(contentType: 'multipart/form-data')
          : null,
    );
    return response.data;
  }

  /// Mettre à jour du contenu
  Future<Map<String, dynamic>> updateContent(
    String contentId,
    Map<String, dynamic> data,
  ) async {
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

  /// Supprimer un commentaire
  Future<void> deleteComment(String contentId, String commentId) async {
    await _api.delete(ApiEndpoints.deleteComment(commentId));
  }

  /// Toggle like
  Future<Map<String, dynamic>> toggleLike(String contentId) async {
    final response = await _api.post(ApiEndpoints.toggleLikeContent(contentId));
    return response.data;
  }

  /// Enregistrer une vue
  Future<void> viewContent(String contentId, {String? source}) async {
    await _api.post(
      ApiEndpoints.viewContent(contentId),
      data: source == null ? null : {'source': source},
    );
  }

  /// Signaler une publication
  Future<void> reportContent(String contentId, String reason) async {
    try {
      await _api.post(
        ApiEndpoints.reportContent(contentId),
        data: {'reason': reason},
      );
    } catch (e) {
      // Ignorer l'erreur silencieusement côté frontend pour le moment
    }
  }

  /// Lister les commentaires
  Future<Map<String, dynamic>> listComments(
    String contentId, {
    int page = 1,
  }) async {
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
  Future<Map<String, dynamic>> getChurchFeed(
    String churchId, {
    int limit = 10,
    int offset = 0,
    String? type,
  }) async {
    final Map<String, dynamic> params = {'limit': limit, 'offset': offset};
    if (type != null) params['type'] = type;

    final response = await _api.get(
      ApiEndpoints.churchFeed(churchId),
      queryParameters: params,
    );
    return _asPaginatedMap(response.data);
  }

  /// Feed public de l'église
  Future<Map<String, dynamic>> getPublicFeed(
    String churchId, {
    int page = 1,
  }) async {
    final response = await _api.get(
      ApiEndpoints.publicFeed(churchId),
      queryParameters: {'page': page},
    );
    return _asPaginatedMap(response.data);
  }

  /// Contenu tendance
  Future<Map<String, dynamic>> getTrending(String churchId) async {
    final response = await _api.get(ApiEndpoints.trending(churchId));
    return _asPaginatedMap(response.data);
  }

  /// Recommandation pour l'utilisateur
  Future<Map<String, dynamic>> getRecommended(String churchId) async {
    final response = await _api.get(ApiEndpoints.recommended(churchId));
    return _asPaginatedMap(response.data);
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
  Future<Map<String, dynamic>> getComingSoon(
    String churchId, {
    int limit = 10,
    int offset = 0,
  }) async {
    final response = await _api.get(
      ApiEndpoints.comingSoon(churchId),
      queryParameters: {'limit': limit, 'offset': offset},
    );
    return _asPaginatedMap(response.data);
  }

  /// Playlists de l'église
  Future<Map<String, dynamic>> listPlaylists({String? churchId}) async {
    final response = await _api.get(
      ApiEndpoints.listPlaylists,
      queryParameters: churchId != null && churchId.isNotEmpty
          ? {'church_id': churchId}
          : null,
    );
    return _asPaginatedMap(response.data);
  }

  Future<Map<String, dynamic>> createPlaylist(
    String churchId, {
    required String title,
    String? description,
    String? coverImageUrl,
  }) async {
    final response = await _api.post(
      ApiEndpoints.createPlaylist,
      data: {
        'church_id': churchId,
        'title': title,
        if (description != null && description.trim().isNotEmpty)
          'description': description.trim(),
        if (coverImageUrl != null && coverImageUrl.trim().isNotEmpty)
          'cover_image_url': coverImageUrl.trim(),
      },
    );
    return response.data;
  }

  Future<Map<String, dynamic>> getPlaylistDetail(String playlistId) async {
    final response = await _api.get(ApiEndpoints.playlistDetail(playlistId));
    return response.data;
  }

  Future<Map<String, dynamic>> addTrackToPlaylist(
    String playlistId,
    String contentId,
  ) async {
    final response = await _api.post(
      ApiEndpoints.addToPlaylist(playlistId),
      data: {'content_id': contentId},
    );
    return response.data;
  }

  Future<Map<String, dynamic>> subscribeToComingSoon(String contentId) async {
    final response = await _api.post(
      ApiEndpoints.subscribeToContent(contentId),
    );
    return response.data;
  }

  Future<Map<String, dynamic>> unsubscribeFromComingSoon(
    String contentId,
  ) async {
    final response = await _api.post(
      ApiEndpoints.unsubscribeFromContent(contentId),
    );
    return response.data;
  }
}
