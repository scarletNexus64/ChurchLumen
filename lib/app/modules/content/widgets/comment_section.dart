import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../controllers/theme_controller.dart';
import '../../../data/models/content_model.dart';

class CommentSection extends StatefulWidget {
  final List<CommentModel> comments;
  final Function(String)? onAddComment;
  final Function(String)? onLikeComment;
  final Future<void> Function(String commentId)? onDeleteComment;
  final String? currentUserId;

  const CommentSection({
    super.key,
    required this.comments,
    this.onAddComment,
    this.onLikeComment,
    this.onDeleteComment,
    this.currentUserId,
  });

  @override
  State<CommentSection> createState() => _CommentSectionState();
}

class _CommentSectionState extends State<CommentSection> {
  final TextEditingController _commentController = TextEditingController();
  final FocusNode _commentFocusNode = FocusNode();

  @override
  void dispose() {
    _commentController.dispose();
    _commentFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final primaryColor = themeController.primaryColor.value;

    return Container(
      decoration: BoxDecoration(
        color: themeController.surfaceColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Text(
                  'Commentaires (${widget.comments.length})',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: themeController.textPrimaryColor,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(Icons.close,
                      color: themeController.textPrimaryColor),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),

          Divider(height: 1, color: themeController.borderColor),

          // Comments list
          Expanded(
            child: widget.comments.isEmpty
                ? _buildEmptyState(themeController)
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: widget.comments.length,
                    itemBuilder: (context, index) {
                      return _buildCommentItem(
                        widget.comments[index],
                        themeController,
                      );
                    },
                  ),
          ),

          // Comment input
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: themeController.surfaceColor,
              border: Border(
                top: BorderSide(
                  color: themeController.borderColor,
                  width: 1,
                ),
              ),
            ),
            child: SafeArea(
              child: Row(
                children: [
                  // User avatar
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: primaryColor.withValues(alpha: 0.2),
                    child: Icon(
                      Icons.person,
                      size: 20,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Input field
                  Expanded(
                    child: TextField(
                      controller: _commentController,
                      focusNode: _commentFocusNode,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: themeController.textPrimaryColor,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Ajouter un commentaire...',
                        hintStyle: GoogleFonts.inter(
                          fontSize: 14,
                          color: themeController.textSecondaryColor,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(
                            color: themeController.borderColor,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(
                            color: themeController.borderColor,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(
                            color: primaryColor,
                            width: 1.5,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        filled: true,
                        fillColor: themeController.backgroundColor,
                      ),
                      maxLines: null,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (value) => _sendComment(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Send button
                  Container(
                    decoration: BoxDecoration(
                      color: primaryColor,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon:
                          const Icon(Icons.send, size: 20, color: Colors.white),
                      onPressed: _sendComment,
                    ),
                  ),
                ],
              ),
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
            Icons.chat_bubble_outline,
            size: 64,
            color: themeController.textSecondaryColor.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Aucun commentaire',
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: themeController.textSecondaryColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Soyez le premier à commenter',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: themeController.textSecondaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentItem(
      CommentModel comment, ThemeController themeController) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          ClipOval(
            child: CachedNetworkImage(
              imageUrl: comment.author.avatarUrl,
              width: 36,
              height: 36,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                color: themeController.borderColor,
              ),
              errorWidget: (context, url, error) => Container(
                color: themeController.borderColor,
                child: Icon(
                  Icons.person,
                  color: themeController.textSecondaryColor,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Comment content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Author name and time
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        comment.author.name,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: themeController.textPrimaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      timeago.format(comment.createdAt, locale: 'fr'),
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: themeController.textSecondaryColor,
                      ),
                    ),
                    if (widget.currentUserId == comment.author.id &&
                        widget.onDeleteComment != null)
                      IconButton(
                        onPressed: () => widget.onDeleteComment!(comment.id),
                        icon: Icon(
                          Icons.delete_outline,
                          size: 18,
                          color: themeController.textSecondaryColor,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                // Comment text
                Text(
                  comment.content,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: themeController.textPrimaryColor,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                // Actions
                Row(
                  children: [
                    InkWell(
                      onTap: () => widget.onLikeComment?.call(comment.id),
                      child: Row(
                        children: [
                          Icon(
                            comment.isLiked
                                ? Icons.favorite
                                : Icons.favorite_border,
                            size: 16,
                            color: comment.isLiked
                                ? Colors.red
                                : themeController.textSecondaryColor,
                          ),
                          if (comment.likesCount > 0) ...[
                            const SizedBox(width: 4),
                            Text(
                              comment.likesCount.toString(),
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: themeController.textSecondaryColor,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    InkWell(
                      onTap: () {
                        _commentFocusNode.requestFocus();
                        _commentController.text = '@${comment.author.name} ';
                      },
                      child: Text(
                        'Répondre',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: themeController.textSecondaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _sendComment() {
    final text = _commentController.text.trim();
    if (text.isNotEmpty) {
      widget.onAddComment?.call(text);
      _commentController.clear();
      Get.snackbar(
        'Succès',
        'Commentaire ajouté!',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    }
  }
}
