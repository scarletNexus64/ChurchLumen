import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../home/views/home_view.dart';
import '../../music/views/music_view.dart';
import '../../events/views/events_view.dart';
import '../../chat/views/chat_view.dart';
import '../../profile/views/profile_view.dart';
import '../controllers/main_layout_controller.dart';
import '../widgets/mini_player_widget.dart';

class MainLayoutView extends GetView<MainLayoutController> {
  const MainLayoutView({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      const HomeView(),
      const MusicView(),
      const EventsView(),
      const ChatView(),
      const ProfileView(),
    ];

    return Scaffold(
      body: Obx(() => Column(
            children: [
              Expanded(
                child: IndexedStack(
                  index: controller.currentIndex.value,
                  children: pages,
                ),
              ),
              const MiniPlayerWidget(),
            ],
          )),
      bottomNavigationBar: Obx(() => Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: BottomNavigationBar(
              currentIndex: controller.currentIndex.value,
              onTap: controller.changePage,
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.white,
              selectedItemColor: const Color(0xFF6366F1),
              unselectedItemColor: const Color(0xFF9CA3AF),
              selectedFontSize: 12,
              unselectedFontSize: 11,
              elevation: 0,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home_rounded),
                  activeIcon: Icon(Icons.home),
                  label: 'Accueil',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.music_note_rounded),
                  activeIcon: Icon(Icons.music_note),
                  label: 'Musique',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.event_rounded),
                  activeIcon: Icon(Icons.event),
                  label: 'Événements',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.chat_bubble_outline_rounded),
                  activeIcon: Icon(Icons.chat_bubble),
                  label: 'Chat',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline_rounded),
                  activeIcon: Icon(Icons.person),
                  label: 'Profil',
                ),
              ],
            ),
          )),
    );
  }
}
