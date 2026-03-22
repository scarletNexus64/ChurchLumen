import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../controllers/theme_controller.dart';
import '../../../data/models/content_model.dart';
import 'media_carousel.dart';
import 'content_type_tag.dart';

class FeedCard extends StatelessWidget {
  final ContentModel content;
  final VoidCallback? onLike;
  final VoidCallback? onComment;
  final VoidCallback? onShare;
  final VoidCallback? onBookmark;
  final VoidCallback? onTap;
  final VoidCallback? onShareToStory;
  final VoidCallback? onReport;

  const FeedCard({
    super.key,
    required this.content,
    this.onLike,
    this.onComment,
    this.onShare,
    this.onBookmark,
    this.onTap,
    this.onShareToStory,
    this.onReport,
  });

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final primaryColor = themeController.primaryColor.value;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: themeController.surfaceColor,
            border: Border(
              bottom: BorderSide(
                color: themeController.borderColor,
                width: 0.5,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Church + Author info
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    // Church logo
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: CachedNetworkImage(
                        imageUrl: content.church.logoUrl,
                        width: 48,
                        height: 48,
                        fit: BoxFit.cover,
                        placeholder: (context, url) =>
                            Container(color: themeController.borderColor),
                        errorWidget: (context, url, error) => Container(
                          color: themeController.borderColor,
                          child: Icon(Icons.church, color: primaryColor),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Church + Author names
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            content.church.name,
                            style: GoogleFonts.inter(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: themeController.textPrimaryColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  content.author.name,
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    color: themeController.textSecondaryColor,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Text(
                                ' • ${timeago.format(content.createdAt, locale: 'fr')}',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: themeController.textSecondaryColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // More menu
                    IconButton(
                      icon: Icon(
                        Icons.more_horiz,
                        color: themeController.textSecondaryColor,
                      ),
                      onPressed: () => _showMoreOptions(context),
                    ),
                  ],
                ),
              ),

              // Content type tag
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ContentTypeTag(type: content.contentType),
              ),

              const SizedBox(height: 12),

              // Title & Description
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      content.title,
                      style: GoogleFonts.inter(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: themeController.textPrimaryColor,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      content.description,
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        color: themeController.textPrimaryColor,
                        height: 1.5,
                      ),
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              // Event details (if event)
              if (content.contentType == 'EVENT' && content.eventDate != null)
                _buildEventDetails(themeController, primaryColor),

              const SizedBox(height: 12),

              // Media carousel
              if (content.mediaUrls.isNotEmpty)
                MediaCarousel(mediaUrls: content.mediaUrls),

              const SizedBox(height: 12),

              // Stats bar (likes, comments, views)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    if (content.likesCount > 0) ...[
                      Icon(Icons.favorite, size: 14, color: Colors.red),
                      const SizedBox(width: 4),
                      Text(
                        _formatCount(content.likesCount),
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: themeController.textSecondaryColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    if (content.commentsCount > 0)
                      Flexible(
                        child: Text(
                          '${_formatCount(content.commentsCount)} commentaire${content.commentsCount > 1 ? 's' : ''}',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: themeController.textSecondaryColor,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    const Spacer(),
                    if (content.viewsCount > 0)
                      Text(
                        '${_formatCount(content.viewsCount)} vues',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: themeController.textSecondaryColor,
                        ),
                      ),
                  ],
                ),
              ),

              // Divider
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Divider(height: 1, color: themeController.borderColor),
              ),

              // Action buttons
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Row(
                  children: [
                    _buildActionButton(
                      icon: content.isLiked
                          ? Icons.favorite
                          : Icons.favorite_border,
                      label: 'J\'aime',
                      color: content.isLiked
                          ? Colors.red
                          : themeController.textSecondaryColor,
                      onTap: onLike,
                    ),
                    _buildActionButton(
                      icon: Icons.chat_bubble_outline,
                      label: 'Commenter',
                      color: themeController.textSecondaryColor,
                      onTap: onComment,
                    ),
                    _buildActionButton(
                      icon: Icons.share_outlined,
                      label: 'Partager',
                      color: themeController.textSecondaryColor,
                      onTap: onShare,
                    ),
                    _buildActionButton(
                      icon: content.isBookmarked
                          ? Icons.bookmark
                          : Icons.bookmark_border,
                      label: 'Enregistrer',
                      color: content.isBookmarked
                          ? primaryColor
                          : themeController.textSecondaryColor,
                      onTap: onBookmark,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 4),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEventDetails(
    ThemeController themeController,
    Color primaryColor,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: primaryColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: primaryColor.withValues(alpha: 0.3)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.calendar_today, size: 18, color: primaryColor),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _formatEventDate(content.eventDate!),
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: themeController.textPrimaryColor,
                    ),
                  ),
                  if (content.location != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          size: 13,
                          color: themeController.textSecondaryColor,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            content.location!,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: themeController.textSecondaryColor,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            if (content.price != null) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: content.price == 0 ? Colors.green : primaryColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  content.price == 0 ? 'Gratuit' : '${content.price} XAF',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: color,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return count.toString();
  }

  String _formatEventDate(DateTime date) {
    final now = DateTime.now();
    final diff = date.difference(now);

    if (diff.inDays == 0) {
      return 'Aujourd\'hui à ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } else if (diff.inDays == 1) {
      return 'Demain à ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } else if (diff.inDays < 7) {
      return 'Dans ${diff.inDays} jours';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  void _showMoreOptions(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    showModalBottomSheet(
      context: context,
      backgroundColor: themeController.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: themeController.borderColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            _buildBottomSheetOption(
              icon: Icons.link,
              label: 'Copier le lien',
              onTap: () {
                Get.back();
                onShare?.call();
              },
            ),
            if (onShareToStory != null)
              _buildBottomSheetOption(
                icon: Icons.auto_stories_outlined,
                label: 'Partager en story',
                onTap: () {
                  Get.back();
                  onShareToStory!.call();
                },
              ),
            _buildBottomSheetOption(
              icon: Icons.bookmark_add_outlined,
              label: 'Sauvegarder',
              onTap: () {
                Get.back();
                onBookmark?.call();
              },
            ),
            _buildBottomSheetOption(
              icon: Icons.report_outlined,
              label: 'Signaler',
              onTap: () {
                Get.back();
                onReport?.call();
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomSheetOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    final themeController = Get.find<ThemeController>();
    return ListTile(
      leading: Icon(icon, color: themeController.textPrimaryColor),
      title: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 15,
          color: themeController.textPrimaryColor,
        ),
      ),
      onTap: onTap,
    );
  }
}
