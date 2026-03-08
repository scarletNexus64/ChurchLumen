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
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => _buildFeedPost(index),
                childCount: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedPost(int index) {
    final postTypes = [
      PostType.announcement,
      PostType.event,
      PostType.testimony,
      PostType.music
    ];
    final postType = postTypes[index % postTypes.length];

    return FeedPostWidget(
      authorName: _getPostAuthor(postType),
      timeAgo: _getPostTime(index),
      content: _getPostContent(postType),
      postType: postType,
      imageUrl:
          (postType == PostType.event || postType == PostType.music) ? '' : null,
      likesCount: 24,
      commentsCount: 5,
      sharesCount: 12,
      isLiked: false,
      isBookmarked: false,
      onLike: () => controller.likePost(index),
      onComment: () => controller.commentOnPost(index),
      onShare: () => controller.sharePost(index),
      onBookmark: () => controller.bookmarkPost(index),
      onMoreOptions: () {},
    );
  }

  String _getPostAuthor(PostType type) {
    switch (type) {
      case PostType.event:
        return 'Commission Jeunesse';
      case PostType.testimony:
        return 'Marie Dupont';
      case PostType.music:
        return 'Artiste Gospel';
      default:
        return 'Église ChristLumen';
    }
  }

  String _getPostTime(int index) {
    final times = ['Il y a 5 min', 'Il y a 1h', 'Il y a 3h', 'Il y a 1 jour'];
    return times[index % times.length];
  }

  String _getPostContent(PostType type) {
    switch (type) {
      case PostType.event:
        return 'Rejoignez-nous ce vendredi pour notre soirée de louange spéciale ! Une nuit de culte inoubliable avec des chants, des prières et la présence de Dieu. 🙏✨';
      case PostType.testimony:
        return 'Je veux partager avec vous comment Dieu a transformé ma vie. Il y a un an, j\'étais perdue, mais aujourd\'hui je suis sauvée et bénie. Gloire à Dieu ! 🙌';
      case PostType.music:
        return 'Nouveau single disponible maintenant ! "Ton amour me suffit" - Un chant de louange puissant pour élever votre esprit. 🎵🎶';
      default:
        return 'Rappel : Culte de dimanche à 10h. Venez nombreux pour adorer ensemble et recevoir la Parole de Dieu. Que Dieu vous bénisse ! ⛪';
    }
  }
}
