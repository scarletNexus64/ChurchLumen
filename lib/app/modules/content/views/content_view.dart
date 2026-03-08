import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../controllers/theme_controller.dart';
import '../controllers/content_controller.dart';
import '../widgets/feed_card.dart';
import '../widgets/comment_section.dart';

class ContentView extends GetView<ContentController> {
  const ContentView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final primaryColor = themeController.primaryColor.value;

    return Scaffold(
      backgroundColor: themeController.backgroundColor,
      appBar: AppBar(
        backgroundColor: themeController.surfaceColor,
        elevation: 0,
        title: Row(
          children: [
            Icon(
              Icons.explore,
              color: primaryColor,
              size: 28,
            ),
            const SizedBox(width: 12),
            Text(
              'Fil d\'actualité',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: themeController.textPrimaryColor,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.notifications_outlined,
              color: themeController.textPrimaryColor,
            ),
            onPressed: () {
              Get.snackbar(
                'Notifications',
                'Aucune nouvelle notification',
                snackPosition: SnackPosition.TOP,
              );
            },
          ),
          IconButton(
            icon: Icon(
              Icons.search,
              color: themeController.textPrimaryColor,
            ),
            onPressed: () {
              Get.snackbar(
                'Recherche',
                'Fonctionnalité de recherche - À venir',
                snackPosition: SnackPosition.TOP,
              );
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            color: themeController.borderColor,
          ),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.contents.isEmpty) {
          return _buildLoadingState(primaryColor);
        }

        if (controller.contents.isEmpty) {
          return _buildEmptyState(themeController);
        }

        return RefreshIndicator(
          onRefresh: () => controller.loadContents(refresh: true),
          color: primaryColor,
          child: ListView.builder(
            controller: controller.scrollController,
            itemCount: controller.contents.length + 1,
            physics: const AlwaysScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              // Loading more indicator at the end
              if (index == controller.contents.length) {
                if (controller.isLoadingMore.value) {
                  return _buildLoadingMoreIndicator(primaryColor);
                } else if (!controller.hasMore.value) {
                  return _buildEndOfFeedMessage(themeController);
                }
                return const SizedBox.shrink();
              }

              final content = controller.contents[index];

              return FeedCard(
                content: content,
                onLike: () => controller.toggleLike(content.id),
                onComment: () => _showComments(context, content.id),
                onShare: () => controller.shareContent(content.id),
                onBookmark: () => controller.toggleBookmark(content.id),
              );
            },
          ),
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.snackbar(
            'Créer',
            'Fonctionnalité de création de contenu - À venir',
            snackPosition: SnackPosition.BOTTOM,
          );
        },
        backgroundColor: primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildLoadingState(Color primaryColor) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
          ),
          const SizedBox(height: 16),
          Text(
            'Chargement du fil...',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeController themeController) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.feed_outlined,
            size: 80,
            color: themeController.textSecondaryColor.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 24),
          Text(
            'Aucun contenu disponible',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: themeController.textPrimaryColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Revenez plus tard pour voir les nouveautés',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: themeController.textSecondaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingMoreIndicator(Color primaryColor) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
        ),
      ),
    );
  }

  Widget _buildEndOfFeedMessage(ThemeController themeController) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 48,
            color: themeController.textSecondaryColor.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Vous êtes à jour !',
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: themeController.textPrimaryColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Vous avez vu tout le contenu disponible',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: themeController.textSecondaryColor,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showComments(BuildContext context, String contentId) {
    final themeController = Get.find<ThemeController>();
    final content = controller.contents.firstWhere((c) => c.id == contentId);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: Get.height * 0.85,
        decoration: BoxDecoration(
          color: themeController.surfaceColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: CommentSection(
          comments: content.comments.isNotEmpty
              ? content.comments
              : [],
          onAddComment: (comment) {
            controller.addComment(contentId, comment);
          },
          onLikeComment: (commentId) {
            controller.likeComment(commentId);
          },
        ),
      ),
    );
  }
}
