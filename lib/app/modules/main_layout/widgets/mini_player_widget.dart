import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../music/controllers/music_controller.dart';

class MiniPlayerWidget extends GetView<MusicController> {
  const MiniPlayerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<MusicController>()) return const SizedBox.shrink();

    return Obx(() {
      final track = controller.currentlyPlaying.value;
      if (track == null) return const SizedBox.shrink();

      final isPlaying = controller.isPlaying.value;

      return Container(
        height: 64,
        margin: const EdgeInsets.only(bottom: 4, left: 8, right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: const Color(0xFF1F2937), // Dark grey like Spotify
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // Progress bar at the top edge of the player
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              child: Obx(
                () => LinearProgressIndicator(
                  value: controller.progress.value,
                  backgroundColor: Colors.transparent,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFF6366F1),
                  ),
                  minHeight: 2,
                ),
              ),
            ),
            Expanded(
              child: Row(
                children: [
                  // Track Image
                  Container(
                    width: 44,
                    height: 44,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      image: track.thumbnailUrl != null
                          ? DecorationImage(
                              image: NetworkImage(track.thumbnailUrl!),
                              fit: BoxFit.cover,
                            )
                          : null,
                      color: const Color(0xFF4F46E5),
                    ),
                    child: track.thumbnailUrl == null
                        ? const Icon(
                            Icons.music_note,
                            color: Colors.white,
                            size: 24,
                          )
                        : null,
                  ),

                  // Track Info
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          track.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          track.author.name,
                          style: const TextStyle(
                            color: Color(0xFF9CA3AF),
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),

                  // Actions
                  IconButton(
                    icon: Icon(
                      track.isLiked ? Icons.favorite : Icons.favorite_border,
                      color: track.isLiked ? Colors.red : Colors.white,
                      size: 24,
                    ),
                    onPressed: () => controller.likeTrack(track.id),
                  ),
                  IconButton(
                    icon: Icon(
                      isPlaying
                          ? Icons.pause_circle_filled
                          : Icons.play_circle_filled,
                      color: Colors.white,
                      size: 36,
                    ),
                    onPressed: () => controller.togglePlay(track),
                  ),
                  const SizedBox(width: 4),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}
