import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/content_model.dart';
import '../../../data/repositories/content_repository.dart';
import '../../../data/services/storage_service.dart';

class MusicController extends GetxController {
  final ContentRepository _contentRepo = ContentRepository();
  final StorageService _storage = Get.find<StorageService>();

  // Music content (AUDIO type contents)
  final RxList<ContentModel> musicList = <ContentModel>[].obs;
  final RxList<Map<String, dynamic>> playlists = <Map<String, dynamic>>[].obs;
  final Rx<ContentModel?> currentlyPlaying = Rx<ContentModel?>(null);

  // Loading
  final RxBool isLoading = false.obs;

  // Playback state
  final RxBool isPlaying = false.obs;
  final RxDouble progress = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    loadMusic();
  }

  /// Load music/audio content
  Future<void> loadMusic() async {
    try {
      isLoading.value = true;
      final data = await _contentRepo.listContents(type: 'AUDIO');
      final results = _extractResults(data);
      musicList.value = results;
    } catch (e) {
      debugPrint('Error loading music: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Play / Pause toggle
  void togglePlay(ContentModel track) {
    if (currentlyPlaying.value != null &&
        currentlyPlaying.value!.id == track.id) {
      isPlaying.value = !isPlaying.value;
    } else {
      currentlyPlaying.value = track;
      isPlaying.value = true;
      // Record view
      _contentRepo.viewContent(track.id);
    }
  }

  /// Like a track
  Future<void> likeTrack(String trackId) async {
    try {
      final result = await _contentRepo.toggleLike(trackId);
      final index = musicList.indexWhere((t) => t.id == trackId);
      if (index != -1) {
        final item = musicList[index];
        musicList[index] = item.copyWith(
          isLiked: result['liked'] ?? !item.isLiked,
        );
      }
    } catch (e) {
      debugPrint('Error liking track: $e');
    }
  }

  /// Refresh
  Future<void> refreshMusic() async {
    await loadMusic();
  }

  List<ContentModel> _extractResults(Map<String, dynamic> data) {
    if (data.containsKey('results')) {
      final list = (data['results'] as List).cast<Map<String, dynamic>>();
      return list.map((e) => ContentModel.fromJson(e)).toList();
    }
    return [ContentModel.fromJson(data)];
  }
}
