import 'dart:io';
import 'package:flutter/material.dart';

class StoryWidget extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final bool isOwn;
  final bool hasStory;
  final VoidCallback? onTap;
  final VoidCallback? onAddTap;

  const StoryWidget({
    super.key,
    required this.name,
    this.imageUrl,
    this.isOwn = false,
    this.hasStory = false,
    this.onTap,
    this.onAddTap,
  });

  @override
  Widget build(BuildContext context) {
    ImageProvider? imageProvider;
    if (hasStory && imageUrl != null) {
      if (imageUrl!.startsWith('http')) {
        imageProvider = NetworkImage(imageUrl!);
      } else {
        imageProvider = FileImage(File(imageUrl!));
      }
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          children: [
            Stack(
              children: [
                // Background Image for attention (Latest Story)
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFF3F4F6),
                    image: imageProvider != null
                        ? DecorationImage(
                            image: imageProvider,
                            fit: BoxFit.cover,
                          )
                        : null,
                    border: Border.all(
                      color: hasStory
                          ? const Color(0xFF6366F1)
                          : const Color(0xFFE5E7EB),
                      width: 2.5,
                    ),
                  ),
                ),
                
                // Add icon for own story if none exists
                if (isOwn && !hasStory)
                  const Positioned.fill(
                    child: Center(
                      child: Icon(
                        Icons.add,
                        color: Color(0xFF6366F1),
                        size: 30,
                      ),
                    ),
                  ),

                if (isOwn)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: GestureDetector(
                      onTap: onAddTap ?? onTap,
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: const Color(0xFF6366F1),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white,
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.add,
                          size: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              isOwn ? 'Ma story' : name,
              style: TextStyle(
                fontSize: 11,
                fontWeight: hasStory ? FontWeight.w600 : FontWeight.normal,
                color: hasStory ? const Color(0xFF1F2937) : const Color(0xFF6B7280),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
