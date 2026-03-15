import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../controllers/theme_controller.dart';
import '../../../data/services/session_service.dart';
import '../../../routes/app_routes.dart';
import '../controllers/content_controller.dart';
import '../widgets/comment_section.dart';
import '../widgets/feed_card.dart';

class ContentView extends GetView<ContentController> {
  const ContentView({super.key});

  static const List<Map<String, String>> _typeOptions = [
    {'label': 'Tout', 'value': ''},
    {'label': 'Posts', 'value': 'POST'},
    {'label': 'Evenements', 'value': 'EVENT'},
    {'label': 'Articles', 'value': 'ARTICLE'},
    {'label': 'Vidéos', 'value': 'VIDEO'},
    {'label': 'Audios', 'value': 'AUDIO'},
    {'label': 'Livres', 'value': 'BOOK'},
  ];

  static const List<Map<String, String>> _createTypeOptions = [
    {'label': 'Post', 'value': 'POST'},
    {'label': 'Article', 'value': 'ARTICLE'},
    {'label': 'Vidéo', 'value': 'VIDEO'},
    {'label': 'Audio', 'value': 'AUDIO'},
    {'label': 'Livre', 'value': 'BOOK'},
  ];

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final primaryColor = themeController.primaryColor.value;
    final pendingContentId = controller.consumePendingRouteContentId();

    if (pendingContentId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showContentDetails(themeController, pendingContentId);
      });
    }

    return Scaffold(
      backgroundColor: themeController.backgroundColor,
      appBar: AppBar(
        backgroundColor: themeController.surfaceColor,
        elevation: 0,
        titleSpacing: 16,
        title: Text(
          'Fil d\'actualité',
          style: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: themeController.textPrimaryColor,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.notifications_outlined,
              color: themeController.textPrimaryColor,
            ),
            onPressed: () => Get.toNamed(AppRoutes.notifications),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(152),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: _buildSearchField(themeController, primaryColor),
              ),
              SizedBox(
                height: 40,
                child: Obx(
                  () => ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemBuilder: (context, index) {
                      final option = _typeOptions[index];
                      final isSelected =
                          controller.currentFilter.value == option['value'];
                      return _FilterChip(
                        label: option['label']!,
                        selected: isSelected,
                        primaryColor: primaryColor,
                        textColor: themeController.textPrimaryColor,
                        borderColor: themeController.borderColor,
                        onTap: () {
                          final value = option['value']!;
                          if (value.isEmpty) {
                            controller.clearFilter();
                          } else {
                            controller.filterByType(value);
                          }
                        },
                      );
                    },
                    separatorBuilder: (_, separatorIndex) =>
                        const SizedBox(width: 8),
                    itemCount: _typeOptions.length,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 36,
                child: Obx(
                  () => ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return _FilterChip(
                          label: 'Toutes les catégories',
                          selected: controller.selectedCategoryId.value.isEmpty,
                          primaryColor: primaryColor,
                          textColor: themeController.textPrimaryColor,
                          borderColor: themeController.borderColor,
                          compact: true,
                          onTap: () => controller.selectCategory(null),
                        );
                      }

                      final category = controller.categories[index - 1];
                      final categoryId = category['id']?.toString() ?? '';
                      final isSelected =
                          controller.selectedCategoryId.value == categoryId;
                      return _FilterChip(
                        label: category['name']?.toString() ?? 'Catégorie',
                        selected: isSelected,
                        primaryColor: primaryColor,
                        textColor: themeController.textPrimaryColor,
                        borderColor: themeController.borderColor,
                        compact: true,
                        onTap: () => controller.selectCategory(categoryId),
                      );
                    },
                    separatorBuilder: (_, separatorIndex) =>
                        const SizedBox(width: 8),
                    itemCount: controller.categories.length + 1,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Divider(height: 1, color: themeController.borderColor),
            ],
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
              if (index == controller.contents.length) {
                if (controller.isLoadingMore.value) {
                  return _buildLoadingMoreIndicator(primaryColor);
                }
                if (!controller.hasMore.value) {
                  return _buildEndOfFeedMessage(themeController);
                }
                return const SizedBox.shrink();
              }

              final content = controller.contents[index];

              return FeedCard(
                content: content,
                onTap: () => _showContentDetails(themeController, content.id),
                onLike: () => controller.toggleLike(content.id),
                onComment: () => _showComments(context, content.id),
                onShare: () => controller.shareContent(content.id),
                onShareToStory: () => controller.shareContentToStory(content),
                onBookmark: () => controller.toggleBookmark(content.id),
                onReport: () => controller.reportContent(content.id),
              );
            },
          ),
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateContentSheet(themeController),
        backgroundColor: primaryColor,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(
          'Publier',
          style: GoogleFonts.inter(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildSearchField(
    ThemeController themeController,
    Color primaryColor,
  ) {
    return TextField(
      controller: controller.searchController,
      onChanged: controller.updateSearchQuery,
      style: GoogleFonts.inter(
        fontSize: 14,
        color: themeController.textPrimaryColor,
      ),
      decoration: InputDecoration(
        hintText: 'Rechercher un contenu, un thème, un message...',
        hintStyle: GoogleFonts.inter(
          fontSize: 14,
          color: themeController.textSecondaryColor,
        ),
        prefixIcon: Icon(
          Icons.search,
          color: themeController.textSecondaryColor,
        ),
        suffixIcon: Obx(() {
          if (controller.searchQuery.value.isEmpty) {
            return const SizedBox.shrink();
          }
          return IconButton(
            icon: Icon(Icons.close, color: themeController.textSecondaryColor),
            onPressed: controller.clearSearch,
          );
        }),
        filled: true,
        fillColor: themeController.backgroundColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: themeController.borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: themeController.borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: primaryColor, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildLoadingState(Color primaryColor) {
    return Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
      ),
    );
  }

  Widget _buildEmptyState(ThemeController themeController) {
    final hasFilters = controller.searchQuery.value.isNotEmpty ||
        controller.currentFilter.value.isNotEmpty ||
        controller.selectedCategoryId.value.isNotEmpty;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              hasFilters ? Icons.search_off : Icons.feed_outlined,
              size: 72,
              color: themeController.textSecondaryColor.withValues(alpha: 0.45),
            ),
            const SizedBox(height: 18),
            Text(
              hasFilters
                  ? 'Aucun contenu ne correspond à vos filtres'
                  : 'Aucun contenu disponible',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: themeController.textPrimaryColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              hasFilters
                  ? 'Essayez un autre mot-clé ou retirez un filtre.'
                  : 'Publiez un message, un article ou un média pour alimenter le fil.',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: themeController.textSecondaryColor,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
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
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      child: Text(
        'Vous avez atteint la fin du fil.',
        style: GoogleFonts.inter(
          fontSize: 13,
          color: themeController.textSecondaryColor,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Future<void> _showComments(BuildContext context, String contentId) async {
    final themeController = Get.find<ThemeController>();
    await controller.loadComments(contentId, refresh: true);

    if (!context.mounted) return;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        height: Get.height * 0.85,
        decoration: BoxDecoration(
          color: themeController.surfaceColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Obx(
          () => CommentSection(
            comments: controller.comments.toList(),
            onAddComment: (comment) async {
              await controller.addComment(contentId, comment);
              await controller.loadComments(contentId, refresh: true);
            },
            onLikeComment: controller.likeComment,
            onDeleteComment: (commentId) async {
              await controller.deleteComment(contentId, commentId);
              await controller.loadComments(contentId, refresh: true);
            },
            currentUserId: Get.find<SessionService>().currentUser.value?.id,
          ),
        ),
      ),
    );
  }

  Future<void> _showContentDetails(
    ThemeController themeController,
    String contentId,
  ) async {
    await controller.loadContentDetail(contentId);

    await Get.bottomSheet(
      Obx(() {
        final content = controller.selectedContent.value;
        if (content == null) {
          return const SizedBox.shrink();
        }

        return Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          decoration: BoxDecoration(
            color: themeController.surfaceColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: themeController.borderColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    content.title,
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: themeController.textPrimaryColor,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    content.description.isEmpty
                        ? 'Aucune description fournie.'
                        : content.description,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      height: 1.5,
                      color: themeController.textSecondaryColor,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _StatPill(
                        icon: Icons.favorite_border,
                        label: '${content.likesCount} likes',
                        themeController: themeController,
                      ),
                      _StatPill(
                        icon: Icons.chat_bubble_outline,
                        label: '${content.commentsCount} commentaires',
                        themeController: themeController,
                      ),
                      _StatPill(
                        icon: Icons.visibility_outlined,
                        label: '${content.viewsCount} vues',
                        themeController: themeController,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              _showComments(Get.context!, content.id),
                          icon: const Icon(Icons.chat_bubble_outline),
                          label: const Text('Commentaires'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => controller.shareContent(content.id),
                          icon: const Icon(Icons.share_outlined),
                          label: const Text('Partager'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => controller.shareContentToStory(content),
                      icon: const Icon(Icons.auto_stories_outlined),
                      label: const Text('Partager en story'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
      isScrollControlled: true,
    );
  }

  Future<void> _showCreateContentSheet(ThemeController themeController) async {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final mediaUrlController = TextEditingController();
    final coverUrlController = TextEditingController();
    final selectedType = 'POST'.obs;
    final selectedCategoryId = ''.obs;
    final isPublic = false.obs;

    await Get.bottomSheet(
      Obx(
        () => Container(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            24 + MediaQuery.of(Get.context!).viewInsets.bottom,
          ),
          decoration: BoxDecoration(
            color: themeController.surfaceColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: themeController.borderColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Nouvelle publication',
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: themeController.textPrimaryColor,
                    ),
                  ),
                  const SizedBox(height: 18),
                  DropdownButtonFormField<String>(
                    initialValue: selectedType.value,
                    items: _createTypeOptions
                        .map(
                          (option) => DropdownMenuItem<String>(
                            value: option['value'],
                            child: Text(option['label']!),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => selectedType.value = value ?? 'POST',
                    decoration: const InputDecoration(labelText: 'Type'),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'Titre'),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: descriptionController,
                    minLines: 4,
                    maxLines: 6,
                    decoration: const InputDecoration(labelText: 'Description'),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: selectedCategoryId.value.isEmpty
                        ? null
                        : selectedCategoryId.value,
                    items: controller.categories
                        .map(
                          (category) => DropdownMenuItem<String>(
                            value: category['id']?.toString() ?? '',
                            child: Text(category['name']?.toString() ?? ''),
                          ),
                        )
                        .toList(),
                    onChanged: (value) =>
                        selectedCategoryId.value = value ?? '',
                    decoration: const InputDecoration(
                      labelText: 'Catégorie (optionnel)',
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: coverUrlController,
                    decoration: const InputDecoration(
                      labelText: 'URL image de couverture (optionnel)',
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: mediaUrlController,
                    decoration: InputDecoration(
                      labelText: switch (selectedType.value) {
                        'AUDIO' => 'URL audio (optionnel)',
                        'VIDEO' => 'URL vidéo (optionnel)',
                        _ => 'URL média/fichier (optionnel)',
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  SwitchListTile.adaptive(
                    value: isPublic.value,
                    onChanged: (value) => isPublic.value = value,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'Publication publique',
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        color: themeController.textPrimaryColor,
                      ),
                    ),
                    subtitle: Text(
                      'Visible hors du cercle interne de l’église',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: themeController.textSecondaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: controller.isCreatingContent.value
                          ? null
                          : () async {
                              if (titleController.text.trim().isEmpty ||
                                  descriptionController.text.trim().isEmpty) {
                                Get.snackbar(
                                  'Champs requis',
                                  'Le titre et la description sont obligatoires.',
                                  snackPosition: SnackPosition.BOTTOM,
                                );
                                return;
                              }

                              try {
                                await controller.createContent(
                                  title: titleController.text,
                                  description: descriptionController.text,
                                  type: selectedType.value,
                                  categoryId: selectedCategoryId.value,
                                  mediaUrl: mediaUrlController.text,
                                  coverImageUrl: coverUrlController.text,
                                  isPublic: isPublic.value,
                                );
                                Get.back();
                              } catch (_) {}
                            },
                      child: controller.isCreatingContent.value
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Publier maintenant'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      isScrollControlled: true,
    );

    titleController.dispose();
    descriptionController.dispose();
    mediaUrlController.dispose();
    coverUrlController.dispose();
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.primaryColor,
    required this.textColor,
    required this.borderColor,
    required this.onTap,
    this.compact = false,
  });

  final String label;
  final bool selected;
  final Color primaryColor;
  final Color textColor;
  final Color borderColor;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 12 : 14,
          vertical: compact ? 7 : 9,
        ),
        decoration: BoxDecoration(
          color: selected ? primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? primaryColor : borderColor),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: compact ? 12 : 13,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : textColor,
          ),
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.icon,
    required this.label,
    required this.themeController,
  });

  final IconData icon;
  final String label;
  final ThemeController themeController;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: themeController.backgroundColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: themeController.textSecondaryColor),
          const SizedBox(width: 8),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: themeController.textPrimaryColor,
            ),
          ),
        ],
      ),
    );
  }
}
