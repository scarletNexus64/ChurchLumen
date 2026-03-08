import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/content_model.dart';

class ContentController extends GetxController {
  // Observable lists
  final contents = <ContentModel>[].obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final hasMore = true.obs;

  // Scroll controller for infinite scroll
  final scrollController = ScrollController();

  // Pagination
  int _currentPage = 1;
  final int _pageSize = 10;

  @override
  void onInit() {
    super.onInit();
    loadContents();
    _setupInfiniteScroll();
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }

  /// Load initial contents
  Future<void> loadContents({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      hasMore.value = true;
    }

    try {
      isLoading.value = true;

      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      // Get mock data
      final mockData = ContentModel.getMockData();

      if (refresh) {
        contents.value = mockData;
      } else {
        contents.addAll(mockData);
      }
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Impossible de charger le contenu',
        snackPosition: SnackPosition.BOTTOM,
      );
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

      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      // For demo, we'll reuse mock data with different IDs
      final mockData = ContentModel.getMockData();
      final newContents = mockData.map((content) {
        return ContentModel(
          id: '${content.id}_page$_currentPage',
          contentType: content.contentType,
          title: content.title,
          description: content.description,
          mediaUrls: content.mediaUrls,
          thumbnailUrl: content.thumbnailUrl,
          church: content.church,
          author: content.author,
          likesCount: content.likesCount,
          commentsCount: content.commentsCount,
          viewsCount: content.viewsCount,
          createdAt: content.createdAt,
          isLiked: content.isLiked,
          eventDate: content.eventDate,
          location: content.location,
          price: content.price,
        );
      }).toList();

      contents.addAll(newContents);

      // For demo, stop after 3 pages
      if (_currentPage >= 3) {
        hasMore.value = false;
      }
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Impossible de charger plus de contenu',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoadingMore.value = false;
    }
  }

  /// Setup infinite scroll listener
  void _setupInfiniteScroll() {
    scrollController.addListener(() {
      if (scrollController.position.pixels >=
          scrollController.position.maxScrollExtent - 200) {
        loadMoreContents();
      }
    });
  }

  /// Toggle like on content
  void toggleLike(String contentId) {
    final index = contents.indexWhere((c) => c.id == contentId);
    if (index != -1) {
      final content = contents[index];
      contents[index] = content.copyWith(
        isLiked: !content.isLiked,
        likesCount: content.isLiked
            ? content.likesCount - 1
            : content.likesCount + 1,
      );
    }
  }

  /// Toggle bookmark on content
  void toggleBookmark(String contentId) {
    final index = contents.indexWhere((c) => c.id == contentId);
    if (index != -1) {
      final content = contents[index];
      contents[index] = content.copyWith(
        isBookmarked: !content.isBookmarked,
      );

      Get.snackbar(
        'Succès',
        content.isBookmarked
            ? 'Retiré des favoris'
            : 'Ajouté aux favoris',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    }
  }

  /// Show comment section
  void showComments(String contentId) {
    final content = contents.firstWhere((c) => c.id == contentId);

    Get.bottomSheet(
      Container(
        height: Get.height * 0.8,
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Will be implemented with CommentSection widget
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text('Commentaires - À implémenter'),
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  /// Share content
  void shareContent(String contentId) {
    // Simulate sharing
    Get.snackbar(
      'Partage',
      'Fonctionnalité de partage - À implémenter',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }

  /// Add comment to content
  void addComment(String contentId, String commentText) {
    final index = contents.indexWhere((c) => c.id == contentId);
    if (index != -1) {
      final content = contents[index];
      contents[index] = content.copyWith(
        commentsCount: content.commentsCount + 1,
      );
    }
  }

  /// Like a comment
  void likeComment(String commentId) {
    // Simulate comment like
    Get.snackbar(
      'Succès',
      'Commentaire aimé!',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 1),
    );
  }
}
