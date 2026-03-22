import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../content/widgets/feed_card.dart';
import '../controllers/home_controller.dart';
import '../widgets/quick_action_widget.dart';
import '../widgets/story_widget.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      body: RefreshIndicator(
        onRefresh: controller.refreshFeed,
        child: CustomScrollView(
          controller: controller.scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // App Bar
            SliverAppBar(
              floating: true,
              backgroundColor: Colors.white,
              elevation: 0,
              title: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(6),
                    child: Image.asset(
                      'assets/images/logo.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Obx(
                      () => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            controller
                                    .currentUser.value?.currentChurch?.title ??
                                'Mon Église',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1F2937),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const Text(
                            'Votre communauté',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF6B7280),
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined),
                  color: const Color(0xFF1F2937),
                  onPressed: () => Get.toNamed(AppRoutes.notifications),
                ),
              ],
            ),

            // Quick Actions
            SliverToBoxAdapter(
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Actions rapides',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 100,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        children: [
                          QuickActionWidget(
                            icon: Icons.volunteer_activism,
                            label: 'Donner',
                            color: const Color(0xFF10B981),
                            onTap: () => controller.handleQuickAction(0),
                          ),
                          QuickActionWidget(
                            icon: Icons.menu_book,
                            label: 'Bible',
                            color: const Color(0xFF8B5CF6),
                            onTap: () => controller.handleQuickAction(1),
                          ),
                          QuickActionWidget(
                            icon: Icons.favorite,
                            label: 'Prière',
                            color: const Color(0xFFEC4899),
                            onTap: () => controller.handleQuickAction(2),
                          ),
                          QuickActionWidget(
                            icon: Icons.groups,
                            label: 'Groupes',
                            color: const Color(0xFF3B82F6),
                            onTap: () => controller.handleQuickAction(3),
                          ),
                          QuickActionWidget(
                            icon: Icons.event,
                            label: 'Événements',
                            color: const Color(0xFFF59E0B),
                            onTap: () => controller.handleQuickAction(4),
                          ),
                          QuickActionWidget(
                            icon: Icons.library_books,
                            label: 'Contenu',
                            color: const Color(0xFF6366F1),
                            onTap: () => controller.handleQuickAction(5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Stories
            SliverToBoxAdapter(
              child: Container(
                color: Colors.white,
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Histoires',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Obx(() {
                      final String currentUserId =
                          controller.currentUser.value?.id ?? '';
                      final myStory = controller.currentUserLatestStory;
                      final bool hasMyStory = myStory != null;
                      final otherStories = controller.latestStoriesByAuthor
                          .where((story) => story.author.id != currentUserId)
                          .take(12)
                          .toList();
                      final myImageUrl = controller.storyPreviewImageUrl(
                        myStory,
                        fallbackImageUrl:
                            controller.currentUser.value?.pictureUrl,
                      );

                      return SizedBox(
                        height: 100,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          children: [
                            StoryWidget(
                              name: 'Ma story',
                              isOwn: true,
                              hasStory: hasMyStory,
                              imageUrl: myImageUrl,
                              onTap: () {
                                if (hasMyStory) {
                                  controller.viewStory(currentUserId);
                                } else {
                                  controller.addStory();
                                }
                              },
                              onAddTap: () => controller.addStory(),
                            ),
                            ...otherStories.map((story) {
                              final author = story.author;
                              final storyAuthorId = author.id.isNotEmpty
                                  ? author.id
                                  : author.name;
                              return StoryWidget(
                                name: author.name,
                                imageUrl: controller.storyPreviewImageUrl(
                                  story,
                                  fallbackImageUrl: author.avatarUrl,
                                ),
                                hasStory: true,
                                onTap: () =>
                                    controller.viewStory(storyAuthorId),
                              );
                            }),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),

            // Feed
            SliverPadding(
              padding: const EdgeInsets.only(top: 8),
              sliver: Obx(() {
                // Si le chargement est en cours et qu'il n'y a pas encore de contenu
                if (controller.isLoading.value &&
                    controller.feedContents.isEmpty) {
                  return const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                // Si le contrôleur a terminé de charger et qu'il n'y a rien
                if (controller.feedContents.isEmpty) {
                  return const SliverFillRemaining(
                    child: Center(
                      child: Text(
                        'Aucun contenu disponible pour le moment',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  );
                }

                return SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    if (index == controller.feedContents.length) {
                      if (controller.hasMoreFeed.value) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(16.0),
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    }
                    return _buildFeedPost(index);
                  }, childCount: controller.feedContents.length + 1),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeedPost(int index) {
    if (index >= controller.feedContents.length) return const SizedBox.shrink();

    final item = controller.feedContents[index];
    return FeedCard(
      content: item,
      onLike: () => controller.likePost(item.id),
      onComment: () => controller.showComments(item.id),
      onShare: () => controller.sharePost(item.id),
      onShareToStory: () => controller.sharePostToStory(item.id),
      onBookmark: () => controller.toggleBookmark(item.id),
      onReport: () => controller.reportPost(item.id),
    );
  }
}
