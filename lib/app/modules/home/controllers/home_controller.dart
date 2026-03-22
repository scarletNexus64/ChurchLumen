import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'dart:async';
import '../../../core/utils/app_config.dart';
import '../../../core/values/app_values.dart';
import '../../../data/demo/demo_data.dart';
import '../../../data/models/content_model.dart';
import '../../../data/models/user_model.dart';
import '../widgets/comments_bottom_sheet.dart';
import '../widgets/story_add_bottom_sheet.dart';
import '../widgets/story_viewer_screen.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/content_repository.dart';
import '../../../data/services/cache_service.dart';
import '../../../data/services/session_service.dart';
import '../../main_layout/controllers/main_layout_controller.dart';
import '../../../routes/app_routes.dart';

class HomeController extends GetxController {
  final ContentRepository _contentRepo = ContentRepository();
  final AuthRepository _authRepo = AuthRepository();
  final SessionService _session = Get.find<SessionService>();
  final CacheService _cache = Get.find<CacheService>();
  final AppConfig _config = AppConfig();

  // User info
  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);

  // Feed data
  final RxList<ContentModel> feedContents = <ContentModel>[].obs;
  final RxList<ContentModel> trendingContents = <ContentModel>[].obs;
  final RxList<ContentModel> stories = <ContentModel>[].obs;

  // Loading states
  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxBool isTrendingLoading = false.obs;

  // Pagination
  final RxBool hasMoreFeed = true.obs;
  int _feedOffset = 0;
  final int _feedLimit = AppValues.defaultPageSize;
  final ScrollController scrollController = ScrollController();
  Worker? _churchWorker;

  // Current church
  String? get currentChurchId => _session.currentChurchId.value;

  ContentModel? get currentUserLatestStory {
    final currentUserId = currentUser.value?.id ?? '';
    return latestStoryForAuthor(currentUserId);
  }

  List<ContentModel> get latestStoriesByAuthor {
    final sortedStories = [...stories]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final seen = <String>{};
    final groupedStories = <ContentModel>[];

    for (final story in sortedStories) {
      final authorKey = story.author.id.isNotEmpty
          ? story.author.id
          : story.author.name.trim();
      if (authorKey.isEmpty || seen.contains(authorKey)) {
        continue;
      }
      seen.add(authorKey);
      groupedStories.add(story);
    }

    return groupedStories;
  }

  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(_onScroll);
    _churchWorker = ever<String?>(_session.currentChurchId, (churchId) {
      if (churchId == null || churchId.isEmpty) {
        feedContents.clear();
        trendingContents.clear();
        stories.clear();
        return;
      }
      unawaited(loadInitialData());
    });
    loadInitialData();
  }

  @override
  void onClose() {
    _churchWorker?.dispose();
    scrollController.dispose();
    super.onClose();
  }

  void _onScroll() {
    if (scrollController.position.pixels >=
        scrollController.position.maxScrollExtent - 200) {
      loadMoreFeed();
    }
  }

  /// Load all initial data
  Future<void> loadInitialData() async {
    if (_config.isDemoMode) {
      currentUser.value = DemoData.demoUser();
      feedContents.value = DemoData.demoFeed();
      trendingContents.value = [...feedContents]
        ..sort((a, b) => b.likesCount.compareTo(a.likesCount));
      stories.value = DemoData.demoStories();
      return;
    }

    await loadUserProfile();
    final churchId = currentChurchId;
    if (churchId == null || churchId.isEmpty) {
      return;
    }

    _loadCachedHomeData(churchId);
    await Future.wait([
      loadFeed(refresh: true),
      loadTrending(forceRefresh: true),
      loadStories(forceRefresh: true),
    ]);
  }

  /// Load user profile
  Future<void> loadUserProfile() async {
    if (_config.isDemoMode) {
      final demoUser = DemoData.demoUser();
      currentUser.value = demoUser;
      await _session.setCurrentUser(demoUser);
      await _session.setCurrentChurchId(demoUser.currentChurch?.id);
      return;
    }

    try {
      await _session.hydrate();
      final cached = _session.currentUser.value;
      if (cached != null) {
        currentUser.value = cached;
      }

      if (currentChurchId == null) {
        final user = await _authRepo.getCurrentUser();
        currentUser.value = user;
        await _session.setCurrentUser(user);
        return;
      }

      _authRepo.getCurrentUser().then((user) async {
        currentUser.value = user;
        await _session.setCurrentUser(user);
      }).catchError((e) {
        debugPrint('Erreur maj user background: $e');
      });
    } catch (e) {
      debugPrint('Error from cache user profile: $e');
    }
  }

  void _loadCachedHomeData(String churchId) {
    final cachedFeed = _cache.readMap(
      AppValues.cacheHomeFeed,
      scope: churchId,
      allowStale: false,
    );
    if (cachedFeed != null) {
      feedContents.value = _extractResults(cachedFeed);
      final nextOffset = cachedFeed['next_offset'];
      hasMoreFeed.value = nextOffset != null;
      if (nextOffset is int) {
        _feedOffset = nextOffset;
      }
    }

    final cachedTrending = _cache.readMap(
      AppValues.cacheHomeTrending,
      scope: churchId,
      allowStale: false,
    );
    if (cachedTrending != null) {
      trendingContents.value = _extractResults(cachedTrending);
    }

    final cachedStories = _cache.readMap(
      AppValues.cacheHomeStories,
      scope: churchId,
      allowStale: false,
    );
    if (cachedStories != null) {
      stories.value = _extractResults(cachedStories);
    }
  }

  /// Load church feed
  Future<void> loadFeed({bool refresh = false}) async {
    if (_config.isDemoMode) {
      feedContents.value = DemoData.demoFeed();
      hasMoreFeed.value = false;
      _feedOffset = feedContents.length;
      return;
    }

    if (currentChurchId == null) return;

    if (refresh) {
      _feedOffset = 0;
      hasMoreFeed.value = true;
    }

    if (!refresh && !hasMoreFeed.value) return;

    try {
      isLoading.value = true;
      final data = await _contentRepo.getChurchFeed(
        currentChurchId!,
        limit: _feedLimit,
        offset: _feedOffset,
      );

      final results = _extractResults(data);

      if (refresh || _feedOffset == 0) {
        feedContents.value = results;
      } else {
        final existingIds = feedContents.map((e) => e.id).toSet();
        feedContents.addAll(results.where((e) => !existingIds.contains(e.id)));
      }

      final dynamic nextOffset = data['next_offset'];
      hasMoreFeed.value = nextOffset != null;
      if (nextOffset is int) {
        _feedOffset = nextOffset;
      } else if (nextOffset is String) {
        _feedOffset = int.tryParse(nextOffset) ?? _feedOffset;
      }

      if (_feedOffset == 0 || refresh) {
        await _cache.saveMap(
          AppValues.cacheHomeFeed,
          data,
          scope: currentChurchId!,
          ttlSeconds: AppValues.shortCacheDuration,
        );
      }
    } catch (e) {
      debugPrint('Error loading feed: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Load stories
  Future<void> loadStories({bool forceRefresh = false}) async {
    if (_config.isDemoMode) {
      stories.value = DemoData.demoStories()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return;
    }

    if (currentChurchId == null) return;
    try {
      final data = await _contentRepo.getChurchFeed(
        currentChurchId!,
        limit: 15,
        offset: 0,
        type: 'STORY',
      );
      final loadedStories = _extractResults(data)
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      stories.value = loadedStories;
      if (forceRefresh) {
        await _cache.saveMap(
          AppValues.cacheHomeStories,
          data,
          scope: currentChurchId!,
          ttlSeconds: AppValues.shortCacheDuration,
        );
      }
    } catch (e) {
      debugPrint('Error loading stories: $e');
    }
  }

  /// Load more feed (pagination)
  Future<void> loadMoreFeed() async {
    if (isLoading.value || !hasMoreFeed.value) return;
    await loadFeed();
  }

  /// Refresh feed
  Future<void> refreshFeed() async {
    isRefreshing.value = true;
    await loadFeed(refresh: true);
    await loadTrending(forceRefresh: true);
    await loadStories(forceRefresh: true);
    isRefreshing.value = false;
  }

  /// Load trending content
  Future<void> loadTrending({bool forceRefresh = false}) async {
    if (_config.isDemoMode) {
      isTrendingLoading.value = false;
      trendingContents.value = [...DemoData.demoFeed()]
        ..sort((a, b) => b.likesCount.compareTo(a.likesCount));
      return;
    }

    if (currentChurchId == null) return;

    try {
      isTrendingLoading.value = true;
      final data = await _contentRepo.getTrending(currentChurchId!);
      trendingContents.value = _extractResults(data);
      if (forceRefresh) {
        await _cache.saveMap(
          AppValues.cacheHomeTrending,
          data,
          scope: currentChurchId!,
          ttlSeconds: AppValues.mediumCacheDuration,
        );
      }
    } catch (e) {
      debugPrint('Error loading trending: $e');
    } finally {
      isTrendingLoading.value = false;
    }
  }

  /// Like a post
  Future<void> likePost(String contentId) async {
    final previousFeed = _findContentById(feedContents, contentId);
    final previousTrending = _findContentById(trendingContents, contentId);
    final previousStory = _findContentById(stories, contentId);

    if (previousFeed == null &&
        previousTrending == null &&
        previousStory == null) {
      return;
    }

    _updateContentAcrossCollections(
      contentId,
      (item) => item.copyWith(
        isLiked: !item.isLiked,
        likesCount: item.isLiked
            ? (item.likesCount > 0 ? item.likesCount - 1 : 0)
            : item.likesCount + 1,
      ),
    );

    if (_config.isDemoMode) {
      return;
    }

    try {
      final result = await _contentRepo.toggleLike(contentId);
      final bool? serverLiked = result['liked'] as bool?;
      final int? likesCount = _parseCount(result['likes_count']);
      if (serverLiked != null) {
        _updateContentAcrossCollections(
          contentId,
          (item) => item.copyWith(
            isLiked: serverLiked,
            likesCount: likesCount ?? item.likesCount,
          ),
        );
      }
    } catch (e) {
      debugPrint('Error liking post: $e');
      _restoreContent(feedContents, previousFeed);
      _restoreContent(trendingContents, previousTrending);
      _restoreContent(stories, previousStory);
    }
  }

  /// Toggle Bookmark
  void toggleBookmark(String contentId) {
    int index = feedContents.indexWhere((c) => c.id == contentId);
    if (index != -1) {
      final item = feedContents[index];
      final isNowBookmarked = !item.isBookmarked;
      feedContents[index] = item.copyWith(isBookmarked: isNowBookmarked);

      Get.snackbar(
        isNowBookmarked ? "Enregistré" : "Retiré",
        isNowBookmarked
            ? "La publication a été enregistrée dans vos favoris."
            : "La publication a été retirée de vos favoris.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.black87,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    }

    // Also update in trending if present
    int trendingIndex = trendingContents.indexWhere((c) => c.id == contentId);
    if (trendingIndex != -1) {
      final item = trendingContents[trendingIndex];
      trendingContents[trendingIndex] = item.copyWith(
        isBookmarked: !item.isBookmarked,
      );
    }
  }

  /// Actions rapides
  void handleQuickAction(int index) {
    if (!Get.isRegistered<MainLayoutController>()) {
      Get.snackbar("Non disponible", "Action non disponible pour le moment");
      return;
    }
    final mainController = Get.find<MainLayoutController>();
    switch (index) {
      case 0: // Donner
        Get.toNamed(AppRoutes.donate);
        break;
      case 1: // Bible
        Get.toNamed(AppRoutes.bible);
        break;
      case 2: // Priere
        Get.toNamed(AppRoutes.testimonies); // Prière/Témoignages are related
        break;
      case 3: // Groupes
        Get.toNamed(AppRoutes.commissions); // Groupes are Commissions
        break;
      case 4: // Evenements (index 2 in main layout)
        mainController.changePage(2);
        break;
      case 5: // Contenu / Medias
        Get.toNamed(AppRoutes.content);
        break;
    }
  }

  /// Commentaires
  void showComments(String contentId) {
    Get.bottomSheet(
      CommentsBottomSheet(contentId: contentId),
      isScrollControlled: true,
    );
  }

  /// Incrementer le compteur de commentaires d'une publication
  void incrementCommentCount(String contentId) {
    final index = feedContents.indexWhere((c) => c.id == contentId);
    if (index != -1) {
      final item = feedContents[index];
      feedContents[index] = item.copyWith(
        commentsCount: item.commentsCount + 1,
      );
    }

    final trendingIndex = trendingContents.indexWhere((c) => c.id == contentId);
    if (trendingIndex != -1) {
      final item = trendingContents[trendingIndex];
      trendingContents[trendingIndex] = item.copyWith(
        commentsCount: item.commentsCount + 1,
      );
    }
  }

  void decrementCommentCount(String contentId) {
    final index = feedContents.indexWhere((c) => c.id == contentId);
    if (index != -1) {
      final item = feedContents[index];
      feedContents[index] = item.copyWith(
        commentsCount: item.commentsCount > 0 ? item.commentsCount - 1 : 0,
      );
    }

    final trendingIndex = trendingContents.indexWhere((c) => c.id == contentId);
    if (trendingIndex != -1) {
      final item = trendingContents[trendingIndex];
      trendingContents[trendingIndex] = item.copyWith(
        commentsCount: item.commentsCount > 0 ? item.commentsCount - 1 : 0,
      );
    }
  }

  /// Incrementer le compteur de partages (views)
  void incrementShareCount(String contentId) {
    final index = feedContents.indexWhere((c) => c.id == contentId);
    if (index != -1) {
      final item = feedContents[index];
      feedContents[index] = item.copyWith(viewsCount: item.viewsCount + 1);
    }

    final trendingIndex = trendingContents.indexWhere((c) => c.id == contentId);
    if (trendingIndex != -1) {
      final item = trendingContents[trendingIndex];
      trendingContents[trendingIndex] = item.copyWith(
        viewsCount: item.viewsCount + 1,
      );
    }
  }

  /// Partager
  void sharePost(String contentId) {
    Clipboard.setData(
      ClipboardData(
        text:
            "Découvrez cette publication sur ChristLumen : https://app.christlumen.com/post/$contentId",
      ),
    );
    incrementShareCount(contentId);
    if (!_config.isDemoMode) {
      _contentRepo.viewContent(
        contentId,
        source: 'SHARE',
      );
    }
    Get.snackbar(
      "Lien copié",
      "Le lien de la publication a été copié dans le presse-papiers !",
      snackPosition: SnackPosition.TOP,
      icon: const Icon(Icons.check_circle, color: Colors.green),
      backgroundColor: Colors.white,
      colorText: Colors.black,
      margin: const EdgeInsets.all(16),
    );
  }

  Future<void> sharePostToStory(String contentId) async {
    final churchId = currentChurchId;
    if (churchId == null || churchId.isEmpty) {
      Get.snackbar(
        "Eglise requise",
        "Selectionnez une eglise avant de publier une story.",
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final content = _findContentById(feedContents, contentId) ??
        _findContentById(trendingContents, contentId);
    if (content == null) return;

    try {
      if (_config.isDemoMode) {
        final story = ContentModel(
          id: 'story-${DateTime.now().millisecondsSinceEpoch}',
          contentType: 'STORY',
          title: 'Partage story',
          description: [
            if (content.title.trim().isNotEmpty) content.title.trim(),
            if (content.description.trim().isNotEmpty)
              content.description.trim(),
          ].join('\n\n'),
          mediaUrls: content.mediaUrls,
          thumbnailUrl: content.thumbnailUrl,
          church: content.church,
          author: currentUser.value != null
              ? AuthorInfo(
                  id: currentUser.value!.id,
                  name: currentUser.value!.name,
                  avatarUrl: currentUser.value!.pictureUrl ?? '',
                )
              : content.author,
          createdAt: DateTime.now(),
        );
        await onStoryCreated(story);
        Get.snackbar(
          "Story publiee",
          "La publication a ete repartagee en story.",
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      final response = await _contentRepo.createContent(churchId, {
        "title": "Partage story",
        "description": [
          if (content.title.trim().isNotEmpty) content.title.trim(),
          if (content.description.trim().isNotEmpty) content.description.trim(),
        ].join("\n\n"),
        "type": "STORY",
        "delivery_type": "DIGITAL",
        if (content.thumbnailUrl?.trim().isNotEmpty == true)
          "cover_image_url": content.thumbnailUrl,
      });

      await _contentRepo.viewContent(contentId, source: 'STORY_SHARE');
      await onStoryCreated(ContentModel.fromJson(response));
      Get.snackbar(
        "Story publiee",
        "La publication a ete repartagee en story.",
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        "Erreur",
        "Impossible de partager cette publication en story.",
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// 3-dots Plus d'options
  void showMoreOptions(String contentId) {
    Get.bottomSheet(
      Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.visibility_off, color: Colors.grey),
              title: const Text("Masquer cette publication"),
              onTap: () {
                Get.back();
                final itemIndex = feedContents.indexWhere(
                  (element) => element.id == contentId,
                );
                if (itemIndex != -1) {
                  final item = feedContents[itemIndex];
                  feedContents.removeAt(itemIndex);
                  Get.snackbar(
                    "Publication masquée",
                    "Cette publication restera masquée de votre fil.",
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: Colors.black87,
                    colorText: Colors.white,
                    mainButton: TextButton(
                      onPressed: () {
                        feedContents.insert(itemIndex, item);
                        if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
                      },
                      child: const Text(
                        "Annuler",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  );
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.auto_stories_outlined),
              title: const Text("Partager en story"),
              onTap: () {
                Get.back();
                sharePostToStory(contentId);
              },
            ),
            ListTile(
              leading: const Icon(Icons.report, color: Colors.red),
              title: const Text(
                "Signaler",
                style: TextStyle(color: Colors.red),
              ),
              onTap: () {
                Get.back();
                _showReportDialog(contentId);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showReportDialog(String contentId) {
    final reasons = [
      "Spam",
      "Contenu inapproprié ou offensant",
      "Fausse information",
      "Harcèlement",
      "Usurpation d'identité",
    ];
    Get.dialog(
      AlertDialog(
        title: const Text(
          "Signaler la publication",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        contentPadding: const EdgeInsets.only(top: 16),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: reasons
              .map(
                (r) => ListTile(
                  title: Text(r),
                  onTap: () {
                    Get.back();
                    if (!_config.isDemoMode) {
                      _contentRepo.reportContent(contentId, r);
                    }
                    Get.snackbar(
                      "Signalement envoyé",
                      "Merci pour votre contribution. Nos modérateurs vont examiner ce contenu.",
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: Colors.green,
                      colorText: Colors.white,
                    );
                  },
                ),
              )
              .toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text("Annuler", style: TextStyle(color: Colors.grey)),
          ),
        ],
      ),
    );
  }

  Future<void> reportPost(String contentId) async {
    if (_config.isDemoMode) {
      Get.snackbar(
        "Signalement envoye",
        "La publication a ete signalee en mode demo.",
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    try {
      await _contentRepo.reportContent(contentId, "Contenu inapproprie");
      Get.snackbar(
        "Signalement envoye",
        "La publication a ete signalee a la moderation.",
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        "Erreur",
        "Impossible de signaler cette publication.",
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Stories
  void addStory() {
    Get.bottomSheet(const StoryAddBottomSheet(), isScrollControlled: true);
  }

  void viewStory(String authorId) {
    final groupedAuthors = latestStoriesByAuthor;
    if (groupedAuthors.isEmpty) return;

    final startIndex = groupedAuthors.indexWhere((story) {
      if (story.author.id.isNotEmpty) {
        return story.author.id == authorId;
      }
      return story.author.name == authorId;
    });
    if (startIndex == -1) return;

    final orderedGroups = <ContentModel>[
      ...groupedAuthors.sublist(startIndex),
      ...groupedAuthors.sublist(0, startIndex),
    ];

    final queue = <ContentModel>[];
    for (final group in orderedGroups) {
      final authorStories = stories.where((item) {
        if (group.author.id.isNotEmpty && item.author.id.isNotEmpty) {
          return item.author.id == group.author.id;
        }
        return item.author.name == group.author.name;
      }).toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      queue.addAll(authorStories);
    }

    if (queue.isEmpty) return;

    Get.to(
      () => StoryViewerScreen(stories: queue, controller: this),
      transition: Transition.downToUp,
    );
  }

  void viewStoryBackend(String storyId) {
    if (_config.isDemoMode) return;
    _contentRepo.viewContent(storyId);
  }

  Future<void> onStoryCreated(ContentModel story) async {
    final existingIndex = stories.indexWhere((item) => item.id == story.id);
    if (existingIndex != -1) {
      stories[existingIndex] = story;
    } else {
      stories.insert(0, story);
    }
    stories.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    stories.refresh();
    if (_config.isDemoMode) {
      return;
    }
    await loadStories(forceRefresh: true);
  }

  ContentModel? latestStoryForAuthor(String authorId) {
    if (authorId.isEmpty) return null;
    final matchingStories = stories.where((story) {
      if (story.author.id.isNotEmpty) {
        return story.author.id == authorId;
      }
      return story.author.name == authorId;
    }).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    if (matchingStories.isEmpty) {
      return null;
    }
    return matchingStories.first;
  }

  String? storyPreviewImageUrl(
    ContentModel? story, {
    String? fallbackImageUrl,
  }) {
    if (story != null) {
      final candidates = <String?>[
        story.thumbnailUrl,
        ...story.mediaUrls,
        story.author.avatarUrl,
        fallbackImageUrl,
      ];
      for (final candidate in candidates) {
        if (candidate != null && candidate.trim().isNotEmpty) {
          return candidate;
        }
      }
    }
    if (fallbackImageUrl != null && fallbackImageUrl.trim().isNotEmpty) {
      return fallbackImageUrl;
    }
    return null;
  }

  /// View content (record view)
  Future<void> viewContent(String contentId) async {
    if (_config.isDemoMode) return;
    try {
      await _contentRepo.viewContent(contentId);
    } catch (e) {
      debugPrint('Error recording view: $e');
    }
  }

  /// Extract results from paginated or flat response
  List<ContentModel> _extractResults(dynamic data) {
    if (data is Map<String, dynamic> && data.containsKey('results')) {
      final list = (data['results'] as List).cast<Map<String, dynamic>>();
      return list.map((e) => ContentModel.fromJson(e)).toList();
    }
    if (data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map((e) => ContentModel.fromJson(e))
          .toList();
    }
    if (data is Map<String, dynamic>) {
      return [ContentModel.fromJson(data)];
    }
    return <ContentModel>[];
  }

  ContentModel? _findContentById(
    List<ContentModel> collection,
    String contentId,
  ) {
    final index = collection.indexWhere((item) => item.id == contentId);
    if (index == -1) {
      return null;
    }
    return collection[index];
  }

  void _restoreContent(
    RxList<ContentModel> collection,
    ContentModel? snapshot,
  ) {
    if (snapshot == null) {
      return;
    }
    final index = collection.indexWhere((item) => item.id == snapshot.id);
    if (index == -1) {
      return;
    }
    collection[index] = snapshot;
  }

  void _updateContentAcrossCollections(
    String contentId,
    ContentModel Function(ContentModel item) transform,
  ) {
    _updateCollection(feedContents, contentId, transform);
    _updateCollection(trendingContents, contentId, transform);
    _updateCollection(stories, contentId, transform);
  }

  void _updateCollection(
    RxList<ContentModel> collection,
    String contentId,
    ContentModel Function(ContentModel item) transform,
  ) {
    final index = collection.indexWhere((item) => item.id == contentId);
    if (index == -1) {
      return;
    }
    collection[index] = transform(collection[index]);
  }

  int? _parseCount(dynamic value) {
    if (value is int) {
      return value;
    }
    if (value is String) {
      return int.tryParse(value);
    }
    return null;
  }
}
