import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/chat_controller.dart';

class ChatView extends GetView<ChatController> {
  const ChatView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      body: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            floating: true,
            backgroundColor: Colors.white,
            elevation: 0,
            title: const Text(
              'Messages',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.search),
                color: const Color(0xFF1F2937),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.more_vert),
                color: const Color(0xFF1F2937),
                onPressed: () {},
              ),
            ],
          ),

          // Categories
          SliverToBoxAdapter(
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _buildCategoryChip('Tous', count: 12, isSelected: true),
                    const SizedBox(width: 8),
                    _buildCategoryChip('Communauté', count: 3),
                    const SizedBox(width: 8),
                    _buildCategoryChip('Commissions', count: 5),
                    const SizedBox(width: 8),
                    _buildCategoryChip('Programmes', count: 2),
                    const SizedBox(width: 8),
                    _buildCategoryChip('Direct', count: 2),
                  ],
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 8)),

          // Conversations List
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _buildConversationCard(index),
              childCount: 15,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: const Color(0xFF6366F1),
        child: const Icon(Icons.edit),
      ),
    );
  }

  Widget _buildCategoryChip(String label,
      {int count = 0, bool isSelected = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFF6366F1) : const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSelected ? const Color(0xFF6366F1) : const Color(0xFFE5E7EB),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : const Color(0xFF6B7280),
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              fontSize: 14,
            ),
          ),
          if (count > 0) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white : const Color(0xFF6366F1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  color: isSelected ? const Color(0xFF6366F1) : Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildConversationCard(int index) {
    final chatTypes = [
      {
        'type': 'Communauté',
        'name': 'Église ChristLumen - Communauté',
        'lastMessage': 'Pasteur: N\'oubliez pas le culte de demain à 10h',
        'time': '10:30',
        'unreadCount': 5,
        'icon': Icons.church,
        'color': const Color(0xFF8B5CF6),
        'isPinned': true,
        'isOnline': true,
      },
      {
        'type': 'Commission',
        'name': 'Commission Louange',
        'lastMessage': 'Marie: Les partitions sont prêtes pour dimanche',
        'time': 'Hier',
        'unreadCount': 2,
        'icon': Icons.music_note,
        'color': const Color(0xFFEC4899),
        'isPinned': true,
        'isOnline': false,
      },
      {
        'type': 'Programme',
        'name': 'Retraite Jeunesse 2026',
        'lastMessage': 'Jean: Qui peut confirmer sa présence?',
        'time': 'Mer',
        'unreadCount': 0,
        'icon': Icons.event,
        'color': const Color(0xFF3B82F6),
        'isPinned': false,
        'isOnline': true,
      },
      {
        'type': 'Direct',
        'name': 'Pasteur David',
        'lastMessage': 'Bonjour, comment allez-vous?',
        'time': '15:45',
        'unreadCount': 1,
        'icon': Icons.person,
        'color': const Color(0xFF10B981),
        'isPinned': false,
        'isOnline': true,
      },
      {
        'type': 'Commission',
        'name': 'Intercession',
        'lastMessage': 'Prions pour la famille Dupont',
        'time': 'Lun',
        'unreadCount': 0,
        'icon': Icons.favorite,
        'color': const Color(0xFFF59E0B),
        'isPinned': false,
        'isOnline': false,
      },
    ];

    final chat = chatTypes[index % chatTypes.length];
    final isPinned = chat['isPinned'] as bool;

    return Container(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 1),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                // Avatar with Online Status
                Stack(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: (chat['color'] as Color).withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        chat['icon'] as IconData,
                        color: chat['color'] as Color,
                        size: 28,
                      ),
                    ),
                    if (chat['isOnline'] as bool)
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 12),

                // Chat Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (isPinned)
                            const Padding(
                              padding: EdgeInsets.only(right: 4),
                              child: Icon(
                                Icons.push_pin,
                                size: 14,
                                color: Color(0xFF6366F1),
                              ),
                            ),
                          Expanded(
                            child: Text(
                              chat['name'] as String,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: (chat['unreadCount'] as int) > 0
                                    ? FontWeight.bold
                                    : FontWeight.w600,
                                color: const Color(0xFF1F2937),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            chat['time'] as String,
                            style: TextStyle(
                              fontSize: 12,
                              color: (chat['unreadCount'] as int) > 0
                                  ? const Color(0xFF6366F1)
                                  : const Color(0xFF9CA3AF),
                              fontWeight: (chat['unreadCount'] as int) > 0
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              chat['lastMessage'] as String,
                              style: TextStyle(
                                fontSize: 14,
                                color: (chat['unreadCount'] as int) > 0
                                    ? const Color(0xFF1F2937)
                                    : const Color(0xFF6B7280),
                                fontWeight: (chat['unreadCount'] as int) > 0
                                    ? FontWeight.w500
                                    : FontWeight.normal,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if ((chat['unreadCount'] as int) > 0) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: const BoxDecoration(
                                color: Color(0xFF6366F1),
                                shape: BoxShape.circle,
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 24,
                                minHeight: 24,
                              ),
                              child: Center(
                                child: Text(
                                  '${chat['unreadCount']}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
