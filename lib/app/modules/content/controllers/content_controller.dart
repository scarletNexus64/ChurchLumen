import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/content_model.dart';
import '../../../data/repositories/content_repository.dart';
import '../../../data/services/storage_service.dart';

class ContentController extends GetxController {
  final ContentRepository _contentRepo = ContentRepository();
  final StorageService _storage = Get.find<StorageService>();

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

  // Current filter
  final RxString currentFilter = ''.obs;

  String? get currentChurchId => _storage.getCurrentChurchId();

  @override
  void onInit() {
    super.onInit();
    loadContents();
    loadCategories();
    _setupInfiniteScroll();
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }

  /// Load contents from API
  Future<void> loadContents({bool refresh = false, String? type}) async {
    if (refresh) {
      _currentPage = 1;
      hasMore.value = true;
    }

    try {
      isLoading.value = true;
      final data = await _contentRepo.listContents(
        page: _currentPage,
        type: type ?? (currentFilter.value.isNotEmpty ? currentFilter.value : null),
      );

      final results = _extractResults(data);

      if (refresh || _currentPage == 1) {
        contents.value = results;
      } else {
        contents.addAll(results);
      }

      hasMore.value = data['next'] != null;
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

  /// Load content detail
  Future<void> loadContentDetail(String contentId) async {
    try {
      isLoading.value = true;
      final data = await _contentRepo.getContentDetail(contentId);
      selectedContent.value = ContentModel.fromJson(data);
      // Record view
      await _contentRepo.viewContent(contentId);
    } catch (e) {
      debugPrint('Error loading content detail: $e');
      Get.snackbar('Erreur', 'Impossible de charger le contenu',
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  /// Toggle like on content
  Future<void> toggleLike(String contentId) async {
    try {
      final result = await _contentRepo.toggleLike(contentId);

      // Update in list
      final index = contents.indexWhere((c) => c.id == contentId);
      if (index != -1) {
        final item = contents[index];
        contents[index] = item.copyWith(
          isLiked: result['liked'] ?? !item.isLiked,
        );
      }

      // Update selected content
      if (selectedContent.value != null &&
          selectedContent.value!.id == contentId) {
        selectedContent.value = selectedContent.value!.copyWith(
          isLiked: result['liked'] ?? !selectedContent.value!.isLiked,
        );
      }
    } catch (e) {
      debugPrint('Error toggling like: $e');
    }
  }

  /// Load comments for content
  Future<void> loadComments(String contentId, {bool refresh = false}) async {
    try {
      isLoadingComments.value = true;
      final data = await _contentRepo.listComments(contentId);
      comments.value = _extractComments(data as Map<String, dynamic>);
    } catch (e) {
      debugPrint('Error loading comments: $e');
    } finally {
      isLoadingComments.value = false;
    }
  }

  /// Add a comment
  Future<void> addComment(String contentId, String text) async {
    try {
      final result = await _contentRepo.addComment(contentId, text);
      final newComment = CommentModel.fromJson(result);
      comments.insert(0, newComment);

      // Update comment count in list
      final index = contents.indexWhere((c) => c.id == contentId);
      if (index != -1) {
        final item = contents[index];
        contents[index] = item.copyWith(
          commentsCount: item.commentsCount + 1,
        );
      }
    } catch (e) {
      debugPrint('Error adding comment: $e');
      Get.snackbar('Erreur', 'Impossible d\'ajouter le commentaire',
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  /// Load categories
  Future<void> loadCategories() async {
    try {
      categories.value = await _contentRepo.listCategories();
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
  List<CommentModel> _extractComments(Map<String, dynamic> data) {
    if (data.containsKey('results')) {
      final list = (data['results'] as List).cast<Map<String, dynamic>>();
      return list.map((e) => CommentModel.fromJson(e)).toList();
    }
    if (data is List) {
      return (data as List).cast<Map<String, dynamic>>().map((e) => CommentModel.fromJson(e)).toList();
    }
    return [CommentModel.fromJson(data)];
  }
}
