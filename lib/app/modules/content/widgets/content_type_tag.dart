import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../controllers/theme_controller.dart';

class ContentTypeTag extends StatelessWidget {
  final String type;

  const ContentTypeTag({
    super.key,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final config = _getTypeConfig(type);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: config.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: config.color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            config.icon,
            size: 14,
            color: config.color,
          ),
          const SizedBox(width: 6),
          Text(
            config.label,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: config.color,
            ),
          ),
        ],
      ),
    );
  }

  _TypeConfig _getTypeConfig(String type) {
    switch (type.toUpperCase()) {
      case 'EVENT':
        return _TypeConfig(
          label: 'Événement',
          icon: Icons.event,
          color: const Color(0xFFEC4899),
        );
      case 'VIDEO':
        return _TypeConfig(
          label: 'Vidéo',
          icon: Icons.play_circle_outline,
          color: const Color(0xFFEF4444),
        );
      case 'AUDIO':
        return _TypeConfig(
          label: 'Audio',
          icon: Icons.headphones,
          color: const Color(0xFFF59E0B),
        );
      case 'ARTICLE':
        return _TypeConfig(
          label: 'Article',
          icon: Icons.article_outlined,
          color: const Color(0xFF3B82F6),
        );
      case 'BOOK':
        return _TypeConfig(
          label: 'Livre',
          icon: Icons.menu_book,
          color: const Color(0xFF8B5CF6),
        );
      case 'POST':
      default:
        return _TypeConfig(
          label: 'Publication',
          icon: Icons.description_outlined,
          color: const Color(0xFF10B981),
        );
    }
  }
}

class _TypeConfig {
  final String label;
  final IconData icon;
  final Color color;

  _TypeConfig({
    required this.label,
    required this.icon,
    required this.color,
  });
}
