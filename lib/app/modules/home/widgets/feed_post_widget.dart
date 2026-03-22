import 'package:flutter/material.dart';

enum PostType {
  announcement,
  event,
  testimony,
  music,
}

class FeedPostWidget extends StatelessWidget {
  final String authorName;
  final String? authorImageUrl;
  final String timeAgo;
  final String content;
  final String? imageUrl;
  final PostType postType;
  final int likesCount;
  final int commentsCount;
  final int sharesCount;
  final bool isLiked;
  final bool isBookmarked;
  final VoidCallback? onLike;
  final VoidCallback? onComment;
  final VoidCallback? onShare;
  final VoidCallback? onBookmark;
  final VoidCallback? onMoreOptions;
  final VoidCallback? onAuthorTap;

  const FeedPostWidget({
    super.key,
    required this.authorName,
    this.authorImageUrl,
    required this.timeAgo,
    required this.content,
    this.imageUrl,
    this.postType = PostType.announcement,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.sharesCount = 0,
    this.isLiked = false,
    this.isBookmarked = false,
    this.onLike,
    this.onComment,
    this.onShare,
    this.onBookmark,
    this.onMoreOptions,
    this.onAuthorTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Post Header
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                GestureDetector(
                  onTap: onAuthorTap,
                  child: CircleAvatar(
                    backgroundColor: const Color(0xFFE5E7EB),
                    backgroundImage: authorImageUrl != null
                        ? NetworkImage(authorImageUrl!)
                        : null,
                    child: authorImageUrl == null
                        ? Icon(
                            _getPostIcon(),
                            color: const Color(0xFF6366F1),
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: onAuthorTap,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          authorName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        Text(
                          timeAgo,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.more_horiz),
                  color: const Color(0xFF9CA3AF),
                  onPressed: onMoreOptions,
                ),
              ],
            ),
          ),

          // Post Content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              content,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF1F2937),
                height: 1.5,
              ),
            ),
          ),

          // Post Image (if applicable)
          if (imageUrl != null)
            Container(
              margin: const EdgeInsets.only(top: 12),
              height: 200,
              width: double.infinity,
              color: const Color(0xFFF3F4F6),
              child: imageUrl!.startsWith('http')
                  ? Image.network(
                      imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Center(
                        child: Icon(
                          _getPostIcon(),
                          size: 64,
                          color: const Color(0xFFD1D5DB),
                        ),
                      ),
                    )
                  : Center(
                      child: Icon(
                        _getPostIcon(),
                        size: 64,
                        color: const Color(0xFFD1D5DB),
                      ),
                    ),
            ),

          // Post Actions
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                _buildPostAction(
                  icon: isLiked ? Icons.favorite : Icons.favorite_border,
                  count: likesCount.toString(),
                  color: isLiked ? Colors.red : const Color(0xFF6B7280),
                  onTap: onLike,
                ),
                const SizedBox(width: 8),
                _buildPostAction(
                  icon: Icons.chat_bubble_outline,
                  count: commentsCount.toString(),
                  onTap: onComment,
                ),
                const SizedBox(width: 8),
                _buildPostAction(
                  icon: Icons.share_outlined,
                  count: sharesCount.toString(),
                  onTap: onShare,
                ),
                const Spacer(),
                _buildPostAction(
                  icon: isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                  count: '',
                  color: isBookmarked
                      ? const Color(0xFF6366F1)
                      : const Color(0xFF6B7280),
                  onTap: onBookmark,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostAction({
    required IconData icon,
    required String count,
    Color? color,
    VoidCallback? onTap,
  }) {
    return TextButton.icon(
      onPressed: onTap,
      icon: Icon(
        icon,
        size: 20,
        color: color ?? const Color(0xFF6B7280),
      ),
      label: count.isNotEmpty
          ? Text(
              count,
              style: TextStyle(
                fontSize: 13,
                color: color ?? const Color(0xFF6B7280),
              ),
            )
          : const SizedBox.shrink(),
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
    );
  }

  IconData _getPostIcon() {
    switch (postType) {
      case PostType.event:
        return Icons.event;
      case PostType.testimony:
        return Icons.favorite;
      case PostType.music:
        return Icons.music_note;
      default:
        return Icons.campaign;
    }
  }
}
