import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/content_model.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/content_repository.dart';
import '../../../data/services/storage_service.dart';

class HomeController extends GetxController {
  final ContentRepository _contentRepo = ContentRepository();
  final AuthRepository _authRepo = AuthRepository();
  final StorageService _storage = Get.find<StorageService>();

  // User info
  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);

  // Feed data
  final RxList<ContentModel> feedContents = <ContentModel>[].obs;
  final RxList<ContentModel> trendingContents = <ContentModel>[].obs;

  // Loading states
  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxBool isTrendingLoading = false.obs;

  // Pagination
  final RxBool hasMoreFeed = true.obs;
  int _feedPage = 1;

  // Current church
  String? get currentChurchId => _storage.getCurrentChurchId();

  @override
  void onInit() {
    super.onInit();
    loadInitialData();
  }

  /// Load all initial data
  Future<void> loadInitialData() async {
    await Future.wait([
      loadUserProfile(),
      loadFeed(),
      loadTrending(),
    ]);
  }

  /// Load user profile
  Future<void> loadUserProfile() async {
    try {
      currentUser.value = await _authRepo.getCurrentUser();
      if (currentUser.value?.currentChurch != null) {
        await _storage.saveCurrentChurchId(currentUser.value!.currentChurch!.id);
      }
    } catch (e) {
      debugPrint('Error loading user profile: $e');
    }
  }

  /// Load church feed
  Future<void> loadFeed({bool refresh = false}) async {
    if (currentChurchId == null) return;

    if (refresh) {
      _feedPage = 1;
      hasMoreFeed.value = true;
    }

    try {
      isLoading.value = true;
      final data = await _contentRepo.getChurchFeed(currentChurchId!, page: _feedPage);

      final results = _extractResults(data);

      if (refresh) {
        feedContents.value = results;
      } else {
        feedContents.addAll(results);
      }

      // Check if there are more pages
      hasMoreFeed.value = data['next'] != null;
    } catch (e) {
      debugPrint('Error loading feed: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Load more feed (pagination)
  Future<void> loadMoreFeed() async {
    if (isLoading.value || !hasMoreFeed.value) return;
    _feedPage++;
    await loadFeed();
  }

  /// Refresh feed
  Future<void> refreshFeed() async {
    isRefreshing.value = true;
    await loadFeed(refresh: true);
    await loadTrending();
    isRefreshing.value = false;
  }

  /// Load trending content
  Future<void> loadTrending() async {
    if (currentChurchId == null) return;

    try {
      isTrendingLoading.value = true;
      final data = await _contentRepo.getTrending(currentChurchId!);
      trendingContents.value = _extractResults(data);
    } catch (e) {
      debugPrint('Error loading trending: $e');
    } finally {
      isTrendingLoading.value = false;
    }
  }

  /// Like a post
  Future<void> likePost(String contentId) async {
    try {
      final result = await _contentRepo.toggleLike(contentId);
      // Refresh the specific item in the feed
      final index = feedContents.indexWhere((c) => c.id == contentId);
      if (index != -1) {
        final item = feedContents[index];
        feedContents[index] = item.copyWith(
          isLiked: result['liked'] ?? !item.isLiked,
        );
      }
    } catch (e) {
      debugPrint('Error liking post: $e');
    }
  }

  /// View content (record view)
  Future<void> viewContent(String contentId) async {
    try {
      await _contentRepo.viewContent(contentId);
    } catch (e) {
      debugPrint('Error recording view: $e');
    }
  }

  /// Extract results from paginated or flat response
  List<ContentModel> _extractResults(Map<String, dynamic> data) {
    if (data.containsKey('results')) {
      final list = (data['results'] as List).cast<Map<String, dynamic>>();
      return list.map((e) => ContentModel.fromJson(e)).toList();
    }
    // If the response itself is a list of items
    return [ContentModel.fromJson(data)];
  }
}
