import 'package:flutter/material.dart';

class StoryWidget extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final bool isOwn;
  final bool hasStory;
  final VoidCallback? onTap;

  const StoryWidget({
    super.key,
    required this.name,
    this.imageUrl,
    this.isOwn = false,
    this.hasStory = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          children: [
            Stack(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: hasStory
                          ? const Color(0xFF6366F1)
                          : const Color(0xFFE5E7EB),
                      width: 3,
                    ),
                  ),
                  child: CircleAvatar(
                    backgroundColor: const Color(0xFFE5E7EB),
                    backgroundImage:
                        imageUrl != null ? NetworkImage(imageUrl!) : null,
                    child: imageUrl == null
                        ? Icon(
                            isOwn ? Icons.add : Icons.person,
                            color: const Color(0xFF6B7280),
                          )
                        : null,
                  ),
                ),
                if (isOwn && !hasStory)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 24,
                      height: 24,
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
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              name,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF6B7280),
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
