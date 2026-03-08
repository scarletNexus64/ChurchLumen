import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/home_controller.dart';
import '../widgets/quick_action_widget.dart';
import '../widgets/story_widget.dart';
import '../widgets/feed_post_widget.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      body: CustomScrollView(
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
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ChristLumen',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    Text(
                      'Votre église',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF6B7280),
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                color: const Color(0xFF1F2937),
                onPressed: () {},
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
                          onTap: () {},
                        ),
                        QuickActionWidget(
                          icon: Icons.menu_book,
                          label: 'Bible',
                          color: const Color(0xFF8B5CF6),
                          onTap: () {},
                        ),
                        QuickActionWidget(
                          icon: Icons.favorite,
                          label: 'Prière',
                          color: const Color(0xFFEC4899),
                          onTap: () {},
                        ),
                        QuickActionWidget(
                          icon: Icons.groups,
                          label: 'Groupes',
                          color: const Color(0xFF3B82F6),
                          onTap: () {},
                        ),
                        QuickActionWidget(
                          icon: Icons.event,
                          label: 'Événements',
                          color: const Color(0xFFF59E0B),
                          onTap: () {},
                        ),
                        QuickActionWidget(
                          icon: Icons.library_books,
                          label: 'Contenu',
                          color: const Color(0xFF6366F1),
                          onTap: () {},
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
                  SizedBox(
                    height: 100,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      children: [
                        StoryWidget(
                          name: 'Ma story',
                          isOwn: true,
                          hasStory: false,
                          onTap: () {},
                        ),
                        StoryWidget(
                          name: 'Pasteur',
                          hasStory: true,
                          onTap: () {},
                        ),
                        StoryWidget(
                          name: 'Chorale',
                          hasStory: true,
                          onTap: () {},
                        ),
                        StoryWidget(
                          name: 'Jeunesse',
                          hasStory: true,
                          onTap: () {},
                        ),
                        StoryWidget(
                          name: 'Femmes',
                          hasStory: true,
                          onTap: () {},
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Feed
          SliverPadding(
            padding: const EdgeInsets.only(top: 8),
            sliver: Obx(() {
              if (controller.isLoading.value && controller.feedContents.isEmpty) {
                return const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              if (controller.feedContents.isEmpty) {
                return const SliverFillRemaining(
                  child: Center(
                    child: Text(
                      'Aucun contenu disponible',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                );
              }

              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (index == controller.feedContents.length) {
                      if (controller.hasMoreFeed.value) {
                        controller.loadMoreFeed();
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
                  },
                  childCount: controller.feedContents.length + 1,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedPost(int index) {
    if (index >= controller.feedContents.length) return const SizedBox.shrink();
    
    final item = controller.feedContents[index];
    final String typeStr = item.contentType;
    
    PostType postType = PostType.announcement;
    if (typeStr == 'EVENT') postType = PostType.event;
    if (typeStr == 'AUDIO') postType = PostType.music;
    if (typeStr == 'TESTIMONY') postType = PostType.testimony;

    final String authorName = item.author.name;
    final String? authorImage = item.author.avatarUrl;
    final String contentText = item.description.isNotEmpty ? item.description : item.title;
    final String? imageUrl = item.thumbnailUrl ?? (item.mediaUrls.isNotEmpty ? item.mediaUrls[0] : null);
    
    final int likes = item.likesCount;
    final int comments = item.commentsCount;
    final int shares = item.viewsCount;
    final bool isLiked = item.isLiked;
    final String id = item.id;

    return FeedPostWidget(
      authorName: authorName,
      authorImageUrl: authorImage,
      timeAgo: 'Récemment', // Could be formatted from item.createdAt
      content: contentText,
      postType: postType,
      imageUrl: imageUrl,
      likesCount: likes,
      commentsCount: comments,
      sharesCount: shares,
      isLiked: isLiked,
      isBookmarked: false,
      onLike: () => controller.likePost(id),
      onComment: () {}, // TODO: Navigate to comments
      onShare: () {},
      onBookmark: () {},
      onMoreOptions: () {},
    );
  }
}

