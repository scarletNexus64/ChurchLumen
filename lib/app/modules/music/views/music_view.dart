import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../controllers/theme_controller.dart';
import '../../../data/models/content_model.dart';
import '../../../routes/app_routes.dart';
import '../controllers/music_controller.dart';

class MusicView extends GetView<MusicController> {
  const MusicView({super.key});

  static const List<Map<String, String>> _filters = [
    {'label': 'Tout', 'value': 'ALL'},
    {'label': 'Favoris', 'value': 'LIKED'},
    {'label': 'Récents', 'value': 'RECENT'},
    {'label': 'À suivre', 'value': 'COMING'},
  ];

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final primaryColor = themeController.primaryColor.value;

    return Scaffold(
      backgroundColor: themeController.backgroundColor,
      body: RefreshIndicator(
        onRefresh: controller.refreshMusic,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              pinned: true,
              backgroundColor: themeController.surfaceColor,
              elevation: 0,
              titleSpacing: 16,
              title: Text(
                'Musique Gospel',
                style: GoogleFonts.inter(
                  fontSize: 22,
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
                preferredSize: const Size.fromHeight(88),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: _buildSearchField(themeController, primaryColor),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: SizedBox(
                  height: 40,
                  child: Obx(
                    () => ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemBuilder: (context, index) {
                        final option = _filters[index];
                        return _MusicFilterChip(
                          label: option['label']!,
                          selected: controller.selectedFilter.value ==
                              option['value'],
                          primaryColor: primaryColor,
                          textColor: themeController.textPrimaryColor,
                          borderColor: themeController.borderColor,
                          onTap: () => controller.setFilter(option['value']!),
                        );
                      },
                      separatorBuilder: (_, separatorIndex) =>
                          const SizedBox(width: 8),
                      itemCount: _filters.length,
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                child: _buildHighlights(themeController, primaryColor),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: Row(
                  children: [
                    Text(
                      'Playlists',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: themeController.textPrimaryColor,
                      ),
                    ),
                    const Spacer(),
                    Obx(() {
                      if (!controller.canManageLibrary) {
                        return const SizedBox.shrink();
                      }
                      return TextButton.icon(
                        onPressed: () =>
                            _showCreatePlaylistSheet(themeController),
                        icon: const Icon(Icons.add),
                        label: const Text('Créer'),
                      );
                    }),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Obx(() {
                final canManageLibrary = controller.canManageLibrary;
                return SizedBox(
                  height: 204,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      if (canManageLibrary)
                        _buildCreatePlaylistCard(themeController, primaryColor),
                      ...controller.playlists.map(
                        (playlist) => Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: _PlaylistCard(
                            playlist: playlist,
                            themeController: themeController,
                            onTap: () =>
                                _showPlaylistDetails(themeController, playlist),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: Text(
                  'Artistes',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: themeController.textPrimaryColor,
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Obx(() {
                if (controller.artists.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Les artistes apparaîtront ici dès que des morceaux seront publiés.',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: themeController.textSecondaryColor,
                      ),
                    ),
                  );
                }
                return SizedBox(
                  height: 42,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemBuilder: (context, index) {
                      final artist = controller.artists[index];
                      return _MusicFilterChip(
                        label: artist,
                        selected: controller.selectedArtist.value == artist,
                        primaryColor: primaryColor,
                        textColor: themeController.textPrimaryColor,
                        borderColor: themeController.borderColor,
                        onTap: () => controller.selectArtist(artist),
                      );
                    },
                    separatorBuilder: (_, separatorIndex) =>
                        const SizedBox(width: 8),
                    itemCount: controller.artists.length,
                  ),
                );
              }),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: Row(
                  children: [
                    Text(
                      'Bibliothèque audio',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: themeController.textPrimaryColor,
                      ),
                    ),
                    const Spacer(),
                    Obx(
                      () => Text(
                        '${controller.visibleTracks.length} titre${controller.visibleTracks.length > 1 ? 's' : ''}',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: themeController.textSecondaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Obx(() {
              if (controller.isLoading.value && controller.musicList.isEmpty) {
                return const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              if (controller.visibleTracks.isEmpty) {
                return SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: _EmptyMusicState(
                      themeController: themeController,
                      hasFilters: controller.searchQuery.value.isNotEmpty ||
                          controller.selectedArtist.value.isNotEmpty ||
                          controller.selectedFilter.value != 'ALL',
                      onCreate: controller.canManageLibrary
                          ? () => _showCreateTrackSheet(themeController)
                          : null,
                    ),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                sliver: SliverList.builder(
                  itemCount: controller.visibleTracks.length,
                  itemBuilder: (context, index) {
                    final track = controller.visibleTracks[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _TrackCard(
                        track: track,
                        isPlaying:
                            controller.currentlyPlaying.value?.id == track.id &&
                                controller.isPlaying.value,
                        themeController: themeController,
                        onPlayPause: () => controller.togglePlay(track),
                        onLike: () => controller.likeTrack(track.id),
                        onShare: () => controller.shareTrack(track),
                        canManageLibrary: controller.canManageLibrary,
                        onAddToPlaylist: () =>
                            _showPlaylistPicker(themeController, track),
                      ),
                    );
                  },
                ),
              );
            }),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
                child: Text(
                  'Sorties prochaines',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: themeController.textPrimaryColor,
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
              sliver: Obx(() {
                if (controller.comingSoon.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Text(
                      'Aucune sortie audio à venir.',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: themeController.textSecondaryColor,
                      ),
                    ),
                  );
                }

                return SliverList.builder(
                  itemCount: controller.comingSoon.length,
                  itemBuilder: (context, index) {
                    final item = controller.comingSoon[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _ComingSoonCard(
                        item: item,
                        themeController: themeController,
                        primaryColor: primaryColor,
                        onSubscribe: () =>
                            controller.toggleComingSoonSubscription(item),
                        onShare: () => controller.shareTrack(item),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
      floatingActionButton: Obx(() {
        if (!controller.canManageLibrary) {
          return const SizedBox.shrink();
        }
        return FloatingActionButton.extended(
          onPressed: () => _showCreateTrackSheet(themeController),
          backgroundColor: primaryColor,
          icon: const Icon(Icons.library_music, color: Colors.white),
          label: Text(
            'Ajouter',
            style: GoogleFonts.inter(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      }),
      bottomNavigationBar: _buildMiniPlayer(themeController, primaryColor),
    );
  }

  Widget _buildSearchField(
    ThemeController themeController,
    Color primaryColor,
  ) {
    return TextField(
      controller: controller.searchController,
      onChanged: controller.updateSearch,
      style: GoogleFonts.inter(
        fontSize: 14,
        color: themeController.textPrimaryColor,
      ),
      decoration: InputDecoration(
        hintText: 'Rechercher un morceau, un artiste, une playlist...',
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

  Widget _buildHighlights(ThemeController themeController, Color primaryColor) {
    return Obx(() {
      final tracks = controller.musicList;
      final favorites = tracks.where((item) => item.isLiked).length;
      final playlists = controller.playlists.length;
      final announcements = controller.comingSoon.length;

      return Row(
        children: [
          Expanded(
            child: _HighlightCard(
              label: 'Morceaux',
              value: '${tracks.length}',
              color: primaryColor,
              themeController: themeController,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _HighlightCard(
              label: 'Favoris',
              value: '$favorites',
              color: const Color(0xFFE11D48),
              themeController: themeController,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _HighlightCard(
              label: 'Playlists',
              value: '$playlists',
              color: const Color(0xFF0EA5E9),
              themeController: themeController,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _HighlightCard(
              label: 'À venir',
              value: '$announcements',
              color: const Color(0xFF10B981),
              themeController: themeController,
            ),
          ),
        ],
      );
    });
  }

  Widget _buildCreatePlaylistCard(
    ThemeController themeController,
    Color primaryColor,
  ) {
    return GestureDetector(
      onTap: () => _showCreatePlaylistSheet(themeController),
      child: Container(
        width: 160,
        decoration: BoxDecoration(
          color: themeController.surfaceColor,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: themeController.borderColor,
            style: BorderStyle.solid,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.add, color: primaryColor, size: 28),
            ),
            const SizedBox(height: 12),
            Text(
              'Créer une playlist',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w700,
                color: themeController.textPrimaryColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Regroupez vos titres préférés',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: themeController.textSecondaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniPlayer(ThemeController themeController, Color primaryColor) {
    return Obx(() {
      final track = controller.currentlyPlaying.value;
      if (track == null) return const SizedBox.shrink();

      return Container(
        decoration: BoxDecoration(
          color: themeController.surfaceColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SliderTheme(
                data: SliderTheme.of(Get.context!).copyWith(
                  trackHeight: 2,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 5,
                  ),
                  overlayShape: const RoundSliderOverlayShape(
                    overlayRadius: 10,
                  ),
                ),
                child: Slider(
                  value: controller.progress.value.clamp(0.0, 1.0),
                  onChanged: controller.seekTo,
                  activeColor: primaryColor,
                  inactiveColor: themeController.borderColor,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: primaryColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.music_note_rounded,
                        color: primaryColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            track.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: themeController.textPrimaryColor,
                            ),
                          ),
                          Text(
                            track.author.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: themeController.textSecondaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        track.isLiked ? Icons.favorite : Icons.favorite_border,
                      ),
                      color: track.isLiked
                          ? Colors.red
                          : themeController.textSecondaryColor,
                      onPressed: () => controller.likeTrack(track.id),
                    ),
                    IconButton.filled(
                      onPressed: () => controller.togglePlay(track),
                      style: IconButton.styleFrom(
                        backgroundColor: primaryColor,
                      ),
                      icon: Icon(
                        controller.isPlaying.value
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Future<void> _showCreateTrackSheet(ThemeController themeController) async {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final audioUrlController = TextEditingController();
    final coverUrlController = TextEditingController();
    final selectedFilePath = RxnString();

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
                    'Ajouter un audio',
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: themeController.textPrimaryColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'Titre'),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: descriptionController,
                    minLines: 3,
                    maxLines: 5,
                    decoration: const InputDecoration(labelText: 'Description'),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: coverUrlController,
                    decoration: const InputDecoration(
                      labelText: 'Image de couverture (optionnel)',
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: audioUrlController,
                    enabled: selectedFilePath.value == null,
                    decoration: const InputDecoration(
                      labelText: 'URL audio (optionnel si fichier choisi)',
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: themeController.backgroundColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            selectedFilePath.value == null
                                ? 'Aucun fichier audio sélectionné'
                                : selectedFilePath.value!.split('/').last,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: themeController.textPrimaryColor,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () async {
                            final path = await controller.pickAudioFile();
                            if (path != null && path.isNotEmpty) {
                              selectedFilePath.value = path;
                            }
                          },
                          icon: const Icon(Icons.upload_file),
                          label: const Text('Choisir'),
                        ),
                      ],
                    ),
                  ),
                  if (selectedFilePath.value != null)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => selectedFilePath.value = null,
                        child: const Text('Retirer le fichier'),
                      ),
                    ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: controller.isCreatingTrack.value
                          ? null
                          : () async {
                              if (titleController.text.trim().isEmpty) {
                                Get.snackbar(
                                  'Titre requis',
                                  'Renseignez au moins le titre du morceau.',
                                  snackPosition: SnackPosition.BOTTOM,
                                );
                                return;
                              }
                              if (selectedFilePath.value == null &&
                                  audioUrlController.text.trim().isEmpty) {
                                Get.snackbar(
                                  'Audio requis',
                                  'Choisissez un fichier audio ou fournissez une URL.',
                                  snackPosition: SnackPosition.BOTTOM,
                                );
                                return;
                              }

                              try {
                                await controller.createTrack(
                                  title: titleController.text,
                                  description: descriptionController.text,
                                  audioUrl: audioUrlController.text,
                                  coverImageUrl: coverUrlController.text,
                                  filePath: selectedFilePath.value,
                                );
                                Get.back();
                              } catch (_) {}
                            },
                      child: controller.isCreatingTrack.value
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Publier le morceau'),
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
    audioUrlController.dispose();
    coverUrlController.dispose();
  }

  Future<void> _showCreatePlaylistSheet(ThemeController themeController) async {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final coverUrlController = TextEditingController();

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
                    'Nouvelle playlist',
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: themeController.textPrimaryColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'Titre'),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: descriptionController,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(labelText: 'Description'),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: coverUrlController,
                    decoration: const InputDecoration(
                      labelText: 'Image de couverture (optionnel)',
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: controller.isCreatingPlaylist.value
                          ? null
                          : () async {
                              if (titleController.text.trim().isEmpty) {
                                Get.snackbar(
                                  'Titre requis',
                                  'Le titre de la playlist est obligatoire.',
                                  snackPosition: SnackPosition.BOTTOM,
                                );
                                return;
                              }

                              try {
                                await controller.createPlaylist(
                                  title: titleController.text,
                                  description: descriptionController.text,
                                  coverImageUrl: coverUrlController.text,
                                );
                                Get.back();
                              } catch (_) {}
                            },
                      child: controller.isCreatingPlaylist.value
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Créer la playlist'),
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
    coverUrlController.dispose();
  }

  Future<void> _showPlaylistPicker(
    ThemeController themeController,
    ContentModel track,
  ) async {
    if (controller.playlists.isEmpty) {
      Get.snackbar(
        'Aucune playlist',
        'Créez d’abord une playlist pour y ajouter des titres.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    await Get.bottomSheet(
      Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        decoration: BoxDecoration(
          color: themeController.surfaceColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
                'Ajouter à une playlist',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: themeController.textPrimaryColor,
                ),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: controller.playlists.length,
                  itemBuilder: (context, index) {
                    final playlist = controller.playlists[index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: themeController.backgroundColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.queue_music),
                      ),
                      title: Text(playlist['title']?.toString() ?? 'Playlist'),
                      subtitle: Text(
                        playlist['description']?.toString() ??
                            'Ajouter ce morceau',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () async {
                        final playlistId = playlist['id']?.toString();
                        if (playlistId == null || playlistId.isEmpty) return;
                        await controller.addTrackToPlaylist(
                          playlistId,
                          track.id,
                        );
                        Get.back();
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Future<void> _showPlaylistDetails(
    ThemeController themeController,
    Map<String, dynamic> playlist,
  ) async {
    final items =
        (playlist['items'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    await Get.bottomSheet(
      Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        decoration: BoxDecoration(
          color: themeController.surfaceColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
                playlist['title']?.toString() ?? 'Playlist',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: themeController.textPrimaryColor,
                ),
              ),
              if ((playlist['description']?.toString() ?? '').isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  playlist['description'].toString(),
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: themeController.textSecondaryColor,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              if (items.isEmpty)
                Text(
                  'Cette playlist est vide pour le moment.',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: themeController.textSecondaryColor,
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: items.length,
                    separatorBuilder: (_, separatorIndex) =>
                        const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final content =
                          item['content'] as Map<String, dynamic>? ?? {};
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: themeController.backgroundColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.music_note),
                        ),
                        title: Text(content['title']?.toString() ?? 'Titre'),
                        subtitle: Text(content['type']?.toString() ?? 'AUDIO'),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }
}

class _MusicFilterChip extends StatelessWidget {
  const _MusicFilterChip({
    required this.label,
    required this.selected,
    required this.primaryColor,
    required this.textColor,
    required this.borderColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color primaryColor;
  final Color textColor;
  final Color borderColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? primaryColor : borderColor),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : textColor,
          ),
        ),
      ),
    );
  }
}

class _HighlightCard extends StatelessWidget {
  const _HighlightCard({
    required this.label,
    required this.value,
    required this.color,
    required this.themeController,
  });

  final String label;
  final String value;
  final Color color;
  final ThemeController themeController;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: themeController.surfaceColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(height: 14),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: themeController.textPrimaryColor,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: themeController.textSecondaryColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _PlaylistCard extends StatelessWidget {
  const _PlaylistCard({
    required this.playlist,
    required this.themeController,
    required this.onTap,
  });

  final Map<String, dynamic> playlist;
  final ThemeController themeController;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final title = playlist['title']?.toString() ?? 'Playlist';
    final description = playlist['description']?.toString() ?? '';
    final items = (playlist['items'] as List?)?.length ?? 0;
    final palette = <Color>[
      const Color(0xFF8B5CF6),
      const Color(0xFFEC4899),
      const Color(0xFF0EA5E9),
      const Color(0xFF10B981),
      const Color(0xFFF59E0B),
      const Color(0xFF6366F1),
    ];
    final accent = palette[title.hashCode.abs() % palette.length];

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 170,
        decoration: BoxDecoration(
          color: themeController.surfaceColor,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 124,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [accent, accent.withValues(alpha: 0.72)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(22),
                ),
              ),
              child: const Center(
                child: Icon(Icons.queue_music, size: 56, color: Colors.white),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w700,
                      color: themeController.textPrimaryColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description.isNotEmpty
                        ? description
                        : '$items titre${items > 1 ? 's' : ''}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: themeController.textSecondaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrackCard extends StatelessWidget {
  const _TrackCard({
    required this.track,
    required this.isPlaying,
    required this.themeController,
    required this.onPlayPause,
    required this.onLike,
    required this.onShare,
    required this.canManageLibrary,
    required this.onAddToPlaylist,
  });

  final ContentModel track;
  final bool isPlaying;
  final ThemeController themeController;
  final VoidCallback onPlayPause;
  final VoidCallback onLike;
  final VoidCallback onShare;
  final bool canManageLibrary;
  final VoidCallback onAddToPlaylist;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: themeController.surfaceColor,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: const Color(0xFF6366F1).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.music_note_rounded,
              color: Color(0xFF6366F1),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  track.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: themeController.textPrimaryColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  track.author.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: themeController.textSecondaryColor,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  children: [
                    Text(
                      '${track.likesCount} j’aime',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: themeController.textSecondaryColor,
                      ),
                    ),
                    Text(
                      '${track.viewsCount} vues',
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
          Column(
            children: [
              IconButton(
                icon: Icon(
                  track.isLiked ? Icons.favorite : Icons.favorite_border,
                ),
                color: track.isLiked
                    ? Colors.red
                    : themeController.textSecondaryColor,
                onPressed: onLike,
              ),
              IconButton(
                icon: const Icon(Icons.playlist_add),
                color: themeController.textSecondaryColor,
                onPressed: canManageLibrary ? onAddToPlaylist : null,
              ),
            ],
          ),
          const SizedBox(width: 4),
          Column(
            children: [
              IconButton.filled(
                onPressed: onPlayPause,
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                ),
                icon: Icon(
                  isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.share_outlined),
                color: themeController.textSecondaryColor,
                onPressed: onShare,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ComingSoonCard extends StatelessWidget {
  const _ComingSoonCard({
    required this.item,
    required this.themeController,
    required this.primaryColor,
    required this.onSubscribe,
    required this.onShare,
  });

  final ContentModel item;
  final ThemeController themeController;
  final Color primaryColor;
  final VoidCallback onSubscribe;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final releaseDate = item.eventDate ?? item.createdAt;
    final remainingDays = releaseDate.difference(DateTime.now()).inDays;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: themeController.surfaceColor,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            width: 78,
            height: 78,
            decoration: BoxDecoration(
              color: primaryColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${remainingDays > 0 ? remainingDays : 0}',
                  style: GoogleFonts.inter(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: primaryColor,
                  ),
                ),
                Text(
                  'jours',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: themeController.textSecondaryColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w700,
                    color: themeController.textPrimaryColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.author.name,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: themeController.textSecondaryColor,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: onSubscribe,
                        icon: const Icon(
                          Icons.notifications_outlined,
                          size: 18,
                        ),
                        label: Text(
                          item.userSubscribed ? 'Abonné' : 'Me notifier',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: onShare,
                      icon: const Icon(Icons.share_outlined),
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
}

class _EmptyMusicState extends StatelessWidget {
  const _EmptyMusicState({
    required this.themeController,
    required this.hasFilters,
    required this.onCreate,
  });

  final ThemeController themeController;
  final bool hasFilters;
  final VoidCallback? onCreate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: themeController.surfaceColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Icon(
            hasFilters ? Icons.search_off : Icons.library_music_outlined,
            size: 68,
            color: themeController.textSecondaryColor.withValues(alpha: 0.45),
          ),
          const SizedBox(height: 16),
          Text(
            hasFilters
                ? 'Aucun audio ne correspond à votre filtre'
                : 'Votre bibliothèque audio est vide',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: themeController.textPrimaryColor,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            hasFilters
                ? 'Essayez une autre recherche ou retirez un artiste sélectionné.'
                : 'Ajoutez des audios et construisez vos playlists depuis cet écran.',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: themeController.textSecondaryColor,
            ),
            textAlign: TextAlign.center,
          ),
          if (onCreate != null) ...[
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add),
              label: const Text('Ajouter un morceau'),
            ),
          ],
        ],
      ),
    );
  }
}
