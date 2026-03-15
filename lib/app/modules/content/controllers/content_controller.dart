import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../core/utils/app_config.dart';
import '../../../data/models/content_model.dart';
import '../../../data/demo/demo_data.dart';
import '../../../data/repositories/content_repository.dart';
import '../../../core/values/app_values.dart';
import '../../../data/services/cache_service.dart';
import '../../../data/services/session_service.dart';
import '../../home/controllers/home_controller.dart';

class ContentController extends GetxController {
  final ContentRepository _contentRepo = ContentRepository();
  final SessionService _session = Get.find<SessionService>();
  final CacheService _cache = Get.find<CacheService>();
  final AppConfig _config = AppConfig();
  final searchController = TextEditingController();

  // Content data
  final RxList<ContentModel> contents = <ContentModel>[].obs;
  final Rx<ContentModel?> selectedContent = Rx<ContentModel?>(null);
  final RxList<CommentModel> comments = <CommentModel>[].obs;
  final RxList<Map<String, dynamic>> categories = <Map<String, dynamic>>[].obs;

  // Loading states
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final isLoadingComments = false.obs;
  final hasMore = true.obs;

  // Scroll controller for infinite scroll
  final scrollController = ScrollController();

  // Pagination
  int _currentPage = 1;
  Worker? _churchWorker;
  String? _lastHandledRouteContentId;

  // Current filter
  final RxString currentFilter = ''.obs;
  final RxString searchQuery = ''.obs;
  final RxString selectedCategoryId = ''.obs;
  final RxBool isCreatingContent = false.obs;

  String? get currentChurchId => _session.currentChurchId.value;
  Worker? _searchWorker;

  @override
  void onInit() {
    super.onInit();
    _churchWorker = ever<String?>(_session.currentChurchId, (churchId) {
      if (churchId == null || churchId.isEmpty) {
        contents.clear();
        selectedContent.value = null;
        comments.clear();
        return;
      }
      loadContents(refresh: true);
    });
    _searchWorker = debounce<String>(
      searchQuery,
      (_) => loadContents(refresh: true),
      time: const Duration(milliseconds: 450),
    );
    loadContents();
    loadCategories();
    _setupInfiniteScroll();
  }

  @override
  void onClose() {
    _churchWorker?.dispose();
    _searchWorker?.dispose();
    searchController.dispose();
    scrollController.dispose();
    super.onClose();
  }

  String? consumePendingRouteContentId() {
    final args = Get.arguments;
    if (args is! Map) return null;
    final contentId = args['contentId']?.toString().trim() ?? '';
    if (contentId.isEmpty || contentId == _lastHandledRouteContentId) {
      return null;
    }
    _lastHandledRouteContentId = contentId;
    return contentId;
  }

  /// Load contents from API
  Future<void> loadContents({
    bool refresh = false,
    String? type,
    String? search,
    String? categoryId,
  }) async {
    if (_config.isDemoMode) {
      final demoItems = DemoData.demoFeed()
          .where((item) => item.contentType != 'STORY')
          .where((item) =>
              type == null || type.isEmpty || item.contentType == type)
          .where((item) {
        final q = (search ?? searchQuery.value).trim().toLowerCase();
        if (q.isEmpty) return true;
        return item.title.toLowerCase().contains(q) ||
            item.description.toLowerCase().contains(q);
      }).toList();
      contents.value = demoItems;
      hasMore.value = false;
      return;
    }

    final churchId = currentChurchId;
    if (churchId == null || churchId.isEmpty) return;

    if (refresh) {
      _currentPage = 1;
      hasMore.value = true;
    }

    final activeType =
        type ?? (currentFilter.value.isNotEmpty ? currentFilter.value : null);
    final activeSearch = search ?? searchQuery.value.trim();
    final activeCategory = categoryId ?? selectedCategoryId.value;
    final cacheScope =
        '$churchId.${activeType ?? 'all'}.${activeCategory.isEmpty ? 'all' : activeCategory}.${activeSearch.isEmpty ? 'feed' : activeSearch}';

    if (_currentPage == 1) {
      final cached = _cache.readMap(
        AppValues.cacheContentList,
        scope: cacheScope,
        allowStale: false,
      );
      if (cached != null) {
        contents.value = _extractResults(cached);
        hasMore.value = cached['next'] != null;
      }
    }

    try {
      isLoading.value = true;
      final data = await _contentRepo.listContents(
        page: _currentPage,
        type: activeType,
        churchId: churchId,
        search: activeSearch,
        categoryId: activeCategory.isEmpty ? null : activeCategory,
      );

      final results = _extractResults(data);

      if (refresh || _currentPage == 1) {
        contents.value = results;
      } else {
        contents.addAll(results);
      }

      hasMore.value = data['next'] != null;
      if (_currentPage == 1) {
        await _cache.saveMap(
          AppValues.cacheContentList,
          data,
          scope: cacheScope,
          ttlSeconds: AppValues.shortCacheDuration,
        );
      }
    } catch (e) {
      debugPrint('Error loading contents: $e');
      if (_currentPage == 1) {
        Get.snackbar(
          'Erreur',
          'Impossible de charger le contenu',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// Load more contents (pagination)
  Future<void> loadMoreContents() async {
    if (isLoadingMore.value || !hasMore.value) return;

    try {
      isLoadingMore.value = true;
      _currentPage++;
      await loadContents();
    } finally {
      isLoadingMore.value = false;
    }
  }

  /// Filter by content type
  void filterByType(String type) {
    currentFilter.value = type;
    loadContents(refresh: true, type: type);
  }

  /// Clear filter
  void clearFilter() {
    currentFilter.value = '';
    loadContents(refresh: true);
  }

  void updateSearchQuery(String value) {
    searchQuery.value = value.trim();
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
    loadContents(refresh: true);
  }

  void selectCategory(String? categoryId) {
    selectedCategoryId.value = categoryId ?? '';
    loadContents(refresh: true);
  }

  /// Load content detail
  Future<void> loadContentDetail(String contentId) async {
    if (_config.isDemoMode) {
      selectedContent.value = DemoData.demoFeed().firstWhereOrNull(
        (item) => item.id == contentId,
      );
      return;
    }
    try {
      isLoading.value = true;
      final data = await _contentRepo.getContentDetail(contentId);
      selectedContent.value = ContentModel.fromJson(data);
      // Record view
      await _contentRepo.viewContent(contentId);
    } catch (e) {
      debugPrint('Error loading content detail: $e');
      Get.snackbar(
        'Erreur',
        'Impossible de charger le contenu',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Toggle like on content
  Future<void> toggleLike(String contentId) async {
    final index = contents.indexWhere((c) => c.id == contentId);
    if (index == -1) return;

    final item = contents[index];
    final previous = item;
    contents[index] = item.copyWith(
      isLiked: !item.isLiked,
      likesCount: item.isLiked
          ? (item.likesCount > 0 ? item.likesCount - 1 : 0)
          : (item.likesCount + 1),
    );

    if (_config.isDemoMode) {
      if (selectedContent.value != null &&
          selectedContent.value!.id == contentId) {
        selectedContent.value = contents[index];
      }
      return;
    }

    try {
      final result = await _contentRepo.toggleLike(contentId);
      final bool? serverLiked = result['liked'] as bool?;
      final int? likesCount = _parseCount(result['likes_count']);
      if (serverLiked != null) {
        final current = contents[index];
        contents[index] = current.copyWith(
          isLiked: serverLiked,
          likesCount: likesCount ?? current.likesCount,
        );
      }

      // Update selected content
      if (selectedContent.value != null &&
          selectedContent.value!.id == contentId) {
        selectedContent.value = contents[index];
      }
    } catch (e) {
      debugPrint('Error toggling like: $e');
      contents[index] = previous;
    }
  }

  int? _parseCount(dynamic value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  /// Load comments for content
  Future<void> loadComments(String contentId, {bool refresh = false}) async {
    if (_config.isDemoMode) {
      comments.value = _findDemoComments(contentId);
      return;
    }
    try {
      isLoadingComments.value = true;
      final data = await _contentRepo.listComments(contentId);
      comments.value = _extractComments(data);
    } catch (e) {
      debugPrint('Error loading comments: $e');
    } finally {
      isLoadingComments.value = false;
    }
  }

  /// Add a comment
  Future<void> addComment(String contentId, String text) async {
    if (_config.isDemoMode) {
      final author = _session.currentUser.value;
      final newComment = CommentModel(
        id: 'comment-${DateTime.now().millisecondsSinceEpoch}',
        author: AuthorInfo(
          id: author?.id ?? 'demo-user',
          name: author?.name ?? 'Demo',
          avatarUrl: author?.pictureUrl ?? '',
        ),
        content: text.trim(),
        createdAt: DateTime.now(),
      );
      comments.insert(0, newComment);
      final index = contents.indexWhere((c) => c.id == contentId);
      if (index != -1) {
        final item = contents[index];
        contents[index] = item.copyWith(commentsCount: item.commentsCount + 1);
      }
      return;
    }
    try {
      final result = await _contentRepo.addComment(contentId, text);
      final newComment = CommentModel.fromJson(result);
      comments.insert(0, newComment);

      // Update comment count in list
      final index = contents.indexWhere((c) => c.id == contentId);
      if (index != -1) {
        final item = contents[index];
        contents[index] = item.copyWith(commentsCount: item.commentsCount + 1);
      }
    } catch (e) {
      debugPrint('Error adding comment: $e');
      Get.snackbar(
        'Erreur',
        'Impossible d\'ajouter le commentaire',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Share content
  Future<void> shareContent(String contentId) async {
    await Clipboard.setData(
      ClipboardData(
        text:
            'Découvrez ce contenu sur ChristLumen : https://app.christlumen.com/content/$contentId',
      ),
    );
    if (!_config.isDemoMode) {
      await _contentRepo.viewContent(contentId, source: 'SHARE');
    }
    Get.snackbar(
      'Lien copié',
      'Le lien du contenu a été copié dans le presse-papiers.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  Future<void> shareContentToStory(ContentModel content) async {
    final churchId = currentChurchId;
    if (churchId == null || churchId.isEmpty) {
      Get.snackbar(
        'Eglise requise',
        'Selectionnez une eglise avant de publier une story.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final descriptionParts = <String>[
      if (content.title.trim().isNotEmpty) content.title.trim(),
      if (content.description.trim().isNotEmpty) content.description.trim(),
    ];

    final payload = <String, dynamic>{
      'title': 'Partage story',
      'description': descriptionParts.join('\n\n'),
      'type': 'STORY',
      'delivery_type': 'DIGITAL',
      if (content.thumbnailUrl?.trim().isNotEmpty == true)
        'cover_image_url': content.thumbnailUrl,
    };

    try {
      if (_config.isDemoMode) {
        final story = ContentModel(
          id: 'story-${DateTime.now().millisecondsSinceEpoch}',
          contentType: 'STORY',
          title: 'Partage story',
          description: descriptionParts.join('\n\n'),
          mediaUrls: content.mediaUrls,
          thumbnailUrl: content.thumbnailUrl,
          church: content.church,
          author: AuthorInfo(
            id: _session.currentUser.value?.id ?? 'demo-user',
            name: _session.currentUser.value?.name ?? 'Demo',
            avatarUrl: _session.currentUser.value?.pictureUrl ?? '',
          ),
          createdAt: DateTime.now(),
        );
        if (Get.isRegistered<HomeController>()) {
          await Get.find<HomeController>().onStoryCreated(story);
        }
        Get.snackbar(
          'Story publiee',
          'Le contenu a ete partage dans les stories.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      final response = await _contentRepo.createContent(churchId, payload);
      await _contentRepo.viewContent(content.id, source: 'STORY_SHARE');
      if (Get.isRegistered<HomeController>()) {
        await Get.find<HomeController>().onStoryCreated(
          ContentModel.fromJson(response),
        );
      }
      Get.snackbar(
        'Story publiee',
        'Le contenu a ete partage dans les stories.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Impossible de partager ce contenu en story.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> reportContent(String contentId) async {
    if (_config.isDemoMode) {
      Get.snackbar(
        'Signalement envoye',
        'Le contenu a ete signale en mode demo.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    try {
      await _contentRepo.reportContent(contentId, 'Contenu inapproprie');
      Get.snackbar(
        'Signalement envoye',
        'Le contenu a ete signale a la moderation.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Impossible de signaler ce contenu.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Toggle bookmark on content
  Future<void> toggleBookmark(String contentId) async {
    try {
      // Toggle locally
      final index = contents.indexWhere((c) => c.id == contentId);
      if (index != -1) {
        final item = contents[index];
        contents[index] = item.copyWith(isBookmarked: !item.isBookmarked);
      }
      if (selectedContent.value != null &&
          selectedContent.value!.id == contentId) {
        selectedContent.value = selectedContent.value!.copyWith(
          isBookmarked: !selectedContent.value!.isBookmarked,
        );
      }
    } catch (e) {
      debugPrint('Error toggling bookmark: $e');
    }
  }

  /// Like a comment
  Future<void> likeComment(String commentId) async {
    try {
      // Toggle locally
      final index = comments.indexWhere((c) => c.id == commentId);
      if (index != -1) {
        final comment = comments[index];
        comments[index] = CommentModel(
          id: comment.id,
          author: comment.author,
          content: comment.content,
          createdAt: comment.createdAt,
          likesCount:
              comment.isLiked ? comment.likesCount - 1 : comment.likesCount + 1,
          isLiked: !comment.isLiked,
        );
      }
    } catch (e) {
      debugPrint('Error liking comment: $e');
    }
  }

  /// Delete a comment
  Future<void> deleteComment(String contentId, String commentId) async {
    if (_config.isDemoMode) {
      comments.removeWhere((c) => c.id == commentId);
      final index = contents.indexWhere((c) => c.id == contentId);
      if (index != -1) {
        final item = contents[index];
        contents[index] = item.copyWith(
          commentsCount: item.commentsCount > 0 ? item.commentsCount - 1 : 0,
        );
      }
      return;
    }
    try {
      await _contentRepo.deleteComment(contentId, commentId);
      comments.removeWhere((c) => c.id == commentId);

      // Update comment count
      final index = contents.indexWhere((c) => c.id == contentId);
      if (index != -1) {
        final item = contents[index];
        contents[index] = item.copyWith(commentsCount: item.commentsCount - 1);
      }
    } catch (e) {
      debugPrint('Error deleting comment: $e');
      Get.snackbar(
        'Erreur',
        'Impossible de supprimer le commentaire',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Load categories
  Future<void> loadCategories() async {
    if (_config.isDemoMode) {
      categories.value = const [
        {'id': 'all', 'name': 'Tous'},
        {'id': 'teachings', 'name': 'Enseignements'},
        {'id': 'events', 'name': 'Evenements'},
        {'id': 'worship', 'name': 'Louange'},
      ];
      return;
    }
    try {
      final cached = _cache.readMap(
        AppValues.cacheContentCategories,
        scope: 'global',
        allowStale: false,
      );
      if (cached != null && cached['results'] is List) {
        categories.value = (cached['results'] as List)
            .whereType<Map<String, dynamic>>()
            .toList();
      }
      categories.value = await _contentRepo.listCategories();
      await _cache.saveMap(
        AppValues.cacheContentCategories,
        {'results': categories.toList()},
        scope: 'global',
        ttlSeconds: AppValues.mediumCacheDuration,
      );
    } catch (e) {
      debugPrint('Error loading categories: $e');
    }
  }

  /// Setup infinite scroll
  void _setupInfiniteScroll() {
    scrollController.addListener(() {
      if (scrollController.position.pixels >=
          scrollController.position.maxScrollExtent - 200) {
        loadMoreContents();
      }
    });
  }

  /// Extract results from API response
  List<ContentModel> _extractResults(Map<String, dynamic> data) {
    if (data.containsKey('results')) {
      final list = (data['results'] as List).cast<Map<String, dynamic>>();
      return list.map((e) => ContentModel.fromJson(e)).toList();
    }
    return [ContentModel.fromJson(data)];
  }

  /// Extract comments from API response
  List<CommentModel> _extractComments(dynamic data) {
    if (data is Map<String, dynamic> && data.containsKey('results')) {
      final list = (data['results'] as List).cast<Map<String, dynamic>>();
      return list.map((e) => CommentModel.fromJson(e)).toList();
    }
    if (data is List) {
      return data
          .cast<Map<String, dynamic>>()
          .map((e) => CommentModel.fromJson(e))
          .toList();
    }
    if (data is Map<String, dynamic>) {
      return [CommentModel.fromJson(data)];
    }
    return <CommentModel>[];
  }

  Future<void> createContent({
    required String title,
    required String description,
    required String type,
    String? categoryId,
    String? mediaUrl,
    String? coverImageUrl,
    bool isPublic = false,
  }) async {
    if (_config.isDemoMode) {
      final currentUser = _session.currentUser.value;
      final created = ContentModel(
        id: 'content-${DateTime.now().millisecondsSinceEpoch}',
        contentType: type,
        title: title.trim(),
        description: description.trim(),
        mediaUrls:
            mediaUrl?.trim().isNotEmpty == true ? [mediaUrl!.trim()] : const [],
        thumbnailUrl: coverImageUrl?.trim().isNotEmpty == true
            ? coverImageUrl!.trim()
            : mediaUrl?.trim().isNotEmpty == true
                ? mediaUrl!.trim()
                : null,
        church: ChurchInfo(
          id: currentChurchId ?? DemoData.demoChurchMini.id,
          name: _session.currentUser.value?.currentChurch?.title ??
              DemoData.demoChurchMini.title,
          logoUrl:
              'https://ui-avatars.com/api/?name=Christ+Lumen&background=1d4ed8&color=fff',
        ),
        author: AuthorInfo(
          id: currentUser?.id ?? 'demo-user',
          name: currentUser?.name ?? 'Demo',
          avatarUrl: currentUser?.pictureUrl ?? '',
        ),
        createdAt: DateTime.now(),
      );
      contents.insert(0, created);
      Get.snackbar(
        'Publication créée',
        'Le contenu de demo est maintenant visible.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final churchId = currentChurchId;
    if (churchId == null || churchId.isEmpty) {
      Get.snackbar(
        'Église requise',
        'Sélectionnez une église avant de publier.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final payload = <String, dynamic>{
      'title': title.trim(),
      'description': description.trim(),
      'type': type,
      'delivery_type': 'DIGITAL',
      'is_public': isPublic,
      'published': true,
    };

    if ((categoryId ?? '').isNotEmpty) {
      payload['category'] = categoryId;
    }

    final cleanedMediaUrl = mediaUrl?.trim() ?? '';
    final cleanedCoverUrl = coverImageUrl?.trim() ?? '';
    if (cleanedCoverUrl.isNotEmpty) {
      payload['cover_image_url'] = cleanedCoverUrl;
    }

    if (cleanedMediaUrl.isNotEmpty) {
      switch (type) {
        case 'AUDIO':
          payload['audio_url'] = cleanedMediaUrl;
          break;
        case 'VIDEO':
          payload['video_url'] = cleanedMediaUrl;
          break;
        default:
          payload['file'] = cleanedMediaUrl;
      }
    }

    try {
      isCreatingContent.value = true;
      await _contentRepo.createContent(churchId, payload);
      await loadContents(refresh: true);
      Get.snackbar(
        'Publication créée',
        'Le contenu est maintenant visible dans le fil.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      debugPrint('Error creating content: $e');
      Get.snackbar(
        'Création impossible',
        'Vérifiez les informations saisies puis réessayez.',
        snackPosition: SnackPosition.BOTTOM,
      );
      rethrow;
    } finally {
      isCreatingContent.value = false;
    }
  }

  List<CommentModel> _findDemoComments(String contentId) {
    final item =
        DemoData.demoFeed().firstWhereOrNull((entry) => entry.id == contentId);
    if (item == null) return <CommentModel>[];
    if (item.comments.isNotEmpty) return item.comments;
    return CommentModel.getMockComments().take(3).toList();
  }
}
