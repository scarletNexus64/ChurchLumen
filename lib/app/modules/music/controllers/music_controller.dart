import 'package:dio/dio.dart' as dio;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:just_audio/just_audio.dart';

import '../../../data/models/content_model.dart';
import '../../../data/repositories/content_repository.dart';
import '../../../data/services/session_service.dart';

class MusicController extends GetxController {
  final ContentRepository _contentRepo = ContentRepository();
  final SessionService _session = Get.find<SessionService>();

  final AudioPlayer audioPlayer = AudioPlayer();
  final searchController = TextEditingController();

  final RxList<ContentModel> musicList = <ContentModel>[].obs;
  final RxList<Map<String, dynamic>> playlists = <Map<String, dynamic>>[].obs;
  final RxList<ContentModel> comingSoon = <ContentModel>[].obs;
  final Rx<ContentModel?> currentlyPlaying = Rx<ContentModel?>(null);

  final RxBool isLoading = false.obs;
  final RxBool isCreatingTrack = false.obs;
  final RxBool isCreatingPlaylist = false.obs;
  final RxBool isPlaying = false.obs;
  final RxDouble progress = 0.0.obs;
  final RxString searchQuery = ''.obs;
  final RxString selectedFilter = 'ALL'.obs;
  final RxString selectedArtist = ''.obs;

  Worker? _searchWorker;
  Worker? _churchWorker;

  String? get currentChurchId => _session.currentChurchId.value;
  bool get canManageLibrary =>
      _session.currentUser.value?.isAdmin == true ||
      _session.currentUser.value?.isSuperAdmin == true;

  @override
  void onInit() {
    super.onInit();

    audioPlayer.playerStateStream.listen((state) {
      isPlaying.value = state.playing;
      if (state.processingState == ProcessingState.completed) {
        isPlaying.value = false;
        progress.value = 0.0;
        audioPlayer.seek(Duration.zero);
        audioPlayer.pause();
      }
    });

    audioPlayer.positionStream.listen((position) {
      final duration = audioPlayer.duration;
      if (duration != null && duration.inMilliseconds > 0) {
        progress.value = position.inMilliseconds / duration.inMilliseconds;
      }
    });

    _searchWorker = debounce<String>(
      searchQuery,
      (_) => loadMusic(),
      time: const Duration(milliseconds: 450),
    );
    _churchWorker = ever<String?>(_session.currentChurchId, (churchId) {
      if (churchId == null || churchId.isEmpty) {
        musicList.clear();
        playlists.clear();
        comingSoon.clear();
        currentlyPlaying.value = null;
        return;
      }
      loadMusicData();
    });

    loadMusicData();
  }

  @override
  void onClose() {
    _searchWorker?.dispose();
    _churchWorker?.dispose();
    searchController.dispose();
    audioPlayer.dispose();
    super.onClose();
  }

  List<String> get artists {
    final values = musicList
        .map((track) => track.author.name.trim())
        .where((name) => name.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    return values;
  }

  List<ContentModel> get visibleTracks {
    Iterable<ContentModel> tracks = musicList;

    if (selectedArtist.value.isNotEmpty) {
      tracks = tracks.where(
        (track) => track.author.name == selectedArtist.value,
      );
    }

    switch (selectedFilter.value) {
      case 'LIKED':
        tracks = tracks.where((track) => track.isLiked);
        break;
      case 'RECENT':
        tracks = tracks.where(
          (track) => track.createdAt.isAfter(
            DateTime.now().subtract(const Duration(days: 14)),
          ),
        );
        break;
      case 'COMING':
        tracks = tracks.where((track) => track.userSubscribed);
        break;
      default:
        break;
    }

    final results = tracks.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return results;
  }

  Future<void> loadMusicData() async {
    await Future.wait([loadMusic(), loadPlaylists(), loadComingSoon()]);
  }

  Future<void> loadMusic() async {
    final churchId = currentChurchId;
    if (churchId == null || churchId.isEmpty) return;

    try {
      isLoading.value = true;
      final data = await _contentRepo.listContents(
        type: 'AUDIO',
        churchId: churchId,
        search: searchQuery.value.trim().isEmpty ? null : searchQuery.value,
        ordering: '-created_at',
      );
      musicList.value = _mergeWithSeededTracks(_extractResults(data), churchId);
    } catch (e) {
      debugPrint('Error loading music: $e');
      musicList.value =
          _mergeWithSeededTracks(const <ContentModel>[], churchId);
      Get.snackbar(
        'Catalogue hors ligne',
        'Le catalogue gospel integre reste disponible pendant le chargement du serveur.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadPlaylists() async {
    final churchId = currentChurchId;
    if (churchId == null || churchId.isEmpty) return;
    try {
      final data = await _contentRepo.listPlaylists(churchId: churchId);
      final raw = data['results'];
      if (raw is List) {
        playlists.value = raw.whereType<Map<String, dynamic>>().toList();
      } else {
        playlists.clear();
      }
    } catch (e) {
      debugPrint('Error loading playlists: $e');
    }
  }

  Future<void> loadComingSoon() async {
    final churchId = currentChurchId;
    if (churchId == null || churchId.isEmpty) return;
    try {
      final data = await _contentRepo.getComingSoon(
        churchId,
        limit: 10,
        offset: 0,
      );
      comingSoon.value = _extractResults(
        data,
      ).where((item) => item.contentType == 'AUDIO').toList();
    } catch (e) {
      debugPrint('Error loading coming soon: $e');
    }
  }

  void updateSearch(String value) {
    searchQuery.value = value.trim();
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
    loadMusic();
  }

  void setFilter(String filter) {
    selectedFilter.value = filter;
  }

  void selectArtist(String artist) {
    if (selectedArtist.value == artist) {
      selectedArtist.value = '';
      return;
    }
    selectedArtist.value = artist;
  }

  Future<void> togglePlay(ContentModel track) async {
    if (currentlyPlaying.value != null &&
        currentlyPlaying.value!.id == track.id) {
      if (audioPlayer.playing) {
        await audioPlayer.pause();
      } else {
        await audioPlayer.play();
      }
      return;
    }

    final audioUrl = _resolveAudioUrl(track);
    if (audioUrl == null) {
      Get.snackbar(
        'Lecture impossible',
        'Aucun média audio exploitable n’est associé à ce contenu.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      currentlyPlaying.value = track;
      isPlaying.value = false;
      progress.value = 0.0;
      await audioPlayer.setUrl(audioUrl);
      await audioPlayer.play();
      if (!_isSeededTrack(track.id)) {
        _contentRepo.viewContent(track.id);
      }
    } catch (e) {
      debugPrint('Error playing audio: $e');
      Get.snackbar(
        'Erreur',
        'Impossible de lire cette piste audio.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> seekTo(double value) async {
    final duration = audioPlayer.duration;
    if (duration == null) return;
    final milliseconds = (duration.inMilliseconds * value).round();
    await audioPlayer.seek(Duration(milliseconds: milliseconds));
  }

  Future<void> likeTrack(String trackId) async {
    final index = musicList.indexWhere((track) => track.id == trackId);
    if (index == -1) return;

    final previous = musicList[index];
    musicList[index] = previous.copyWith(
      isLiked: !previous.isLiked,
      likesCount: previous.isLiked
          ? (previous.likesCount > 0 ? previous.likesCount - 1 : 0)
          : previous.likesCount + 1,
    );

    if (_isSeededTrack(trackId)) {
      return;
    }

    try {
      final result = await _contentRepo.toggleLike(trackId);
      final current = musicList[index];
      musicList[index] = current.copyWith(
        isLiked: result['liked'] == true,
        likesCount: _parseCount(result['likes_count']) ?? current.likesCount,
      );

      if (currentlyPlaying.value?.id == trackId) {
        currentlyPlaying.value = musicList[index];
      }
    } catch (e) {
      debugPrint('Error liking track: $e');
      musicList[index] = previous;
    }
  }

  Future<void> shareTrack(ContentModel track) async {
    await Clipboard.setData(
      ClipboardData(
        text:
            'Découvrez "${track.title}" sur ChristLumen : https://app.christlumen.com/content/${track.id}',
      ),
    );
    Get.snackbar(
      'Lien copié',
      'Le lien de ce titre a été copié dans le presse-papiers.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  Future<void> toggleComingSoonSubscription(ContentModel item) async {
    final wasSubscribed = item.userSubscribed;
    try {
      if (wasSubscribed) {
        await _contentRepo.unsubscribeFromComingSoon(item.id);
      } else {
        await _contentRepo.subscribeToComingSoon(item.id);
      }
      await loadComingSoon();
      Get.snackbar(
        'Notifications',
        wasSubscribed
            ? 'Vous ne serez plus notifié pour cette sortie.'
            : 'Vous serez notifié à la sortie de ce contenu.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      debugPrint('Error toggling coming soon subscription: $e');
      Get.snackbar(
        'Erreur',
        'Impossible de mettre à jour cet abonnement.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> createTrack({
    required String title,
    required String description,
    String? audioUrl,
    String? coverImageUrl,
    String? filePath,
  }) async {
    final churchId = currentChurchId;
    if (churchId == null || churchId.isEmpty) {
      Get.snackbar(
        'Église requise',
        'Sélectionnez une église avant de publier un audio.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    if (!canManageLibrary) {
      Get.snackbar(
        'Accès refusé',
        'Seuls les responsables de l’église peuvent publier des audios.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isCreatingTrack.value = true;
      dynamic payload;
      if (filePath != null && filePath.isNotEmpty) {
        payload = dio.FormData.fromMap({
          'title': title.trim(),
          'description': description.trim(),
          'type': 'AUDIO',
          'delivery_type': 'DIGITAL',
          if (coverImageUrl != null && coverImageUrl.trim().isNotEmpty)
            'cover_image_url': coverImageUrl.trim(),
          'file': await dio.MultipartFile.fromFile(filePath),
        });
      } else {
        payload = {
          'title': title.trim(),
          'description': description.trim(),
          'type': 'AUDIO',
          'delivery_type': 'DIGITAL',
          if (audioUrl != null && audioUrl.trim().isNotEmpty)
            'audio_url': audioUrl.trim(),
          if (coverImageUrl != null && coverImageUrl.trim().isNotEmpty)
            'cover_image_url': coverImageUrl.trim(),
        };
      }

      await _contentRepo.createContent(churchId, payload);
      await loadMusic();
      Get.snackbar(
        'Audio publié',
        'Le morceau a été ajouté à la bibliothèque.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      debugPrint('Error creating track: $e');
      Get.snackbar(
        'Création impossible',
        'Vérifiez le fichier ou l’URL audio puis réessayez.',
        snackPosition: SnackPosition.BOTTOM,
      );
      rethrow;
    } finally {
      isCreatingTrack.value = false;
    }
  }

  Future<String?> pickAudioFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['mp3', 'wav', 'm4a', 'aac', 'ogg'],
    );
    final file = result?.files.single;
    return file?.path;
  }

  Future<void> createPlaylist({
    required String title,
    String? description,
    String? coverImageUrl,
  }) async {
    final churchId = currentChurchId;
    if (churchId == null || churchId.isEmpty) return;
    if (!canManageLibrary) {
      Get.snackbar(
        'Accès refusé',
        'Seuls les responsables de l’église peuvent créer des playlists.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isCreatingPlaylist.value = true;
      await _contentRepo.createPlaylist(
        churchId,
        title: title.trim(),
        description: description,
        coverImageUrl: coverImageUrl,
      );
      await loadPlaylists();
      Get.snackbar(
        'Playlist créée',
        'La playlist est disponible dans la section musique.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      debugPrint('Error creating playlist: $e');
      Get.snackbar(
        'Erreur',
        'Impossible de créer cette playlist.',
        snackPosition: SnackPosition.BOTTOM,
      );
      rethrow;
    } finally {
      isCreatingPlaylist.value = false;
    }
  }

  Future<void> addTrackToPlaylist(String playlistId, String trackId) async {
    if (_isSeededTrack(trackId)) {
      Get.snackbar(
        'Indisponible',
        'Ajoutez d\'abord ce morceau a la bibliotheque de l\'eglise pour le ranger dans une playlist.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    if (!canManageLibrary) {
      Get.snackbar(
        'Accès refusé',
        'Seuls les responsables de l’église peuvent modifier les playlists.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    try {
      await _contentRepo.addTrackToPlaylist(playlistId, trackId);
      await loadPlaylists();
      Get.snackbar(
        'Playlist mise à jour',
        'Le morceau a été ajouté à la playlist.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      debugPrint('Error adding track to playlist: $e');
      Get.snackbar(
        'Impossible',
        'Le morceau est peut-être déjà présent dans cette playlist.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> refreshMusic() async {
    await loadMusicData();
  }

  List<ContentModel> _extractResults(Map<String, dynamic> data) {
    if (data.containsKey('results')) {
      final list = (data['results'] as List).cast<Map<String, dynamic>>();
      return list.map((e) => ContentModel.fromJson(e)).toList();
    }
    return [ContentModel.fromJson(data)];
  }

  List<ContentModel> _mergeWithSeededTracks(
    List<ContentModel> serverTracks,
    String churchId,
  ) {
    final seeded = _seededGospelTracks(churchId);
    final existingKeys = serverTracks
        .map((item) => '${item.title}::${item.author.name}'.toLowerCase())
        .toSet();
    final merged = <ContentModel>[
      ...serverTracks,
      ...seeded.where(
        (item) => !existingKeys
            .contains('${item.title}::${item.author.name}'.toLowerCase()),
      ),
    ];
    merged.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return merged;
  }

  bool _isSeededTrack(String trackId) => trackId.startsWith('seed-gospel-');

  List<ContentModel> _seededGospelTracks(String churchId) {
    final churchName =
        _session.currentUser.value?.currentChurch?.title ?? 'ChristLumen';
    final church = ChurchInfo(
      id: churchId,
      name: churchName,
      logoUrl:
          'https://ui-avatars.com/api/?name=${Uri.encodeComponent(churchName)}&background=0f766e&color=fff',
    );

    return [
      ContentModel(
        id: 'seed-gospel-1',
        contentType: 'AUDIO',
        title: 'Nobody Like You',
        description:
            'Titre gospel integre au catalogue pour offrir une experience d\'ecoute immediate.',
        mediaUrls: const [
          'https://archive.org/download/john-cando-nobody-like-you/John%20Cando%20-%20Nobody%20Like%20You.mp3',
        ],
        thumbnailUrl:
            'https://ui-avatars.com/api/?name=John+Cando&background=1d4ed8&color=fff',
        church: church,
        author: AuthorInfo(
          id: 'artist-john-cando',
          name: 'John Cando',
          avatarUrl:
              'https://ui-avatars.com/api/?name=John+Cando&background=1d4ed8&color=fff',
        ),
        likesCount: 18,
        commentsCount: 4,
        viewsCount: 120,
        createdAt: DateTime(2025, 11, 1),
      ),
      ContentModel(
        id: 'seed-gospel-2',
        contentType: 'AUDIO',
        title: 'Were Lo Ma Se',
        description:
            'Chant d\'adoration ajoute comme contenu de base pour la section musique.',
        mediaUrls: const [
          'https://archive.org/download/omoyemi__oladele__were__lo__ma__se__/omoyemi__oladele__were__lo__ma__se__.mp3',
        ],
        thumbnailUrl:
            'https://ui-avatars.com/api/?name=Omoyemi+Oladele&background=7c3aed&color=fff',
        church: church,
        author: AuthorInfo(
          id: 'artist-omoyemi-oladele',
          name: 'Omoyemi Oladele',
          avatarUrl:
              'https://ui-avatars.com/api/?name=Omoyemi+Oladele&background=7c3aed&color=fff',
        ),
        likesCount: 21,
        commentsCount: 6,
        viewsCount: 168,
        createdAt: DateTime(2025, 10, 12),
      ),
      ContentModel(
        id: 'seed-gospel-3',
        contentType: 'AUDIO',
        title: 'Ese',
        description:
            'Titre de gratitude inclus pour garder la section musique complete avant l\'integration API finale.',
        mediaUrls: const [
          'https://archive.org/download/esemiraclefranciswww.amenradio.net/Ese%20-%20Miracle%20Francis%20%5Bwww.AmenRadio.net%5D.mp3',
        ],
        thumbnailUrl:
            'https://ui-avatars.com/api/?name=Miracle+Francis&background=ea580c&color=fff',
        church: church,
        author: AuthorInfo(
          id: 'artist-miracle-francis',
          name: 'Miracle Francis',
          avatarUrl:
              'https://ui-avatars.com/api/?name=Miracle+Francis&background=ea580c&color=fff',
        ),
        likesCount: 13,
        commentsCount: 3,
        viewsCount: 96,
        createdAt: DateTime(2025, 9, 8),
      ),
      ContentModel(
        id: 'seed-gospel-4',
        contentType: 'AUDIO',
        title: 'Son Of God',
        description:
            'Morceau gospel integre pour enrichir immediatement la bibliotheque audio.',
        mediaUrls: const [
          'https://archive.org/download/danesonofgod/Dan%20E%20-%20Son%20Of%20God.mp3',
        ],
        thumbnailUrl:
            'https://ui-avatars.com/api/?name=Dan+E&background=be123c&color=fff',
        church: church,
        author: AuthorInfo(
          id: 'artist-dan-e',
          name: 'Dan E',
          avatarUrl:
              'https://ui-avatars.com/api/?name=Dan+E&background=be123c&color=fff',
        ),
        likesCount: 11,
        commentsCount: 2,
        viewsCount: 84,
        createdAt: DateTime(2025, 8, 21),
      ),
    ];
  }

  String? _resolveAudioUrl(ContentModel track) {
    if (track.mediaUrls.isEmpty && track.thumbnailUrl != null) {
      return null;
    }
    final candidates = track.mediaUrls.where((item) => item.trim().isNotEmpty);
    for (final candidate in candidates) {
      final lower = candidate.toLowerCase();
      if (lower.endsWith('.mp3') ||
          lower.endsWith('.wav') ||
          lower.endsWith('.m4a') ||
          lower.endsWith('.aac') ||
          lower.endsWith('.ogg') ||
          lower.contains('audio')) {
        return candidate;
      }
    }
    return null;
  }

  int? _parseCount(dynamic value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }
}
