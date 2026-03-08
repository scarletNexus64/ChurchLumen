import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/profile_controller.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      body: CustomScrollView(
        slivers: [
          // User Info Card
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 60, 16, 0),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 20,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        // Avatar
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFF6366F1),
                              width: 4,
                            ),
                            color: const Color(0xFFF3F4F6),
                          ),
                          child: const Icon(
                            Icons.person,
                            size: 50,
                            color: Color(0xFF6366F1),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Name
                        const Text(
                          'Jean Dupont',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(height: 4),

                        // Email
                        const Text(
                          'jean.dupont@email.com',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Stats
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildStatItem('Groupes', '5'),
                            Container(
                              width: 1,
                              height: 40,
                              color: const Color(0xFFE5E7EB),
                            ),
                            _buildStatItem('Événements', '12'),
                            Container(
                              width: 1,
                              height: 40,
                              color: const Color(0xFFE5E7EB),
                            ),
                            _buildStatItem('Dons', '8'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Settings Button
                  Positioned(
                    top: 12,
                    right: 12,
                    child: IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.settings),
                      color: const Color(0xFF6B7280),
                      style: IconButton.styleFrom(
                        backgroundColor: const Color(0xFFF9FAFB),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Sections
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Column(
                children: [
                  // Mon Église Section
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Mon Église',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              _buildMenuItem(
                                icon: Icons.church,
                                title: 'Église ChristLumen',
                                subtitle: 'Église active',
                                trailing: const Icon(
                                  Icons.check_circle,
                                  color: Color(0xFF10B981),
                                ),
                              ),
                              const Divider(height: 1),
                              _buildMenuItem(
                                icon: Icons.group,
                                title: 'Mes commissions',
                                subtitle: '3 commissions',
                              ),
                              const Divider(height: 1),
                              _buildMenuItem(
                                icon: Icons.groups,
                                title: 'Mes groupes',
                                subtitle: '2 groupes de prière',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Activités Section
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Mes Activités',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              _buildMenuItem(
                                icon: Icons.event,
                                title: 'Mes événements',
                                subtitle: '12 événements',
                              ),
                              const Divider(height: 1),
                              _buildMenuItem(
                                icon: Icons.volunteer_activism,
                                title: 'Historique des dons',
                                subtitle: '8 contributions',
                              ),
                              const Divider(height: 1),
                              _buildMenuItem(
                                icon: Icons.bookmark,
                                title: 'Contenus sauvegardés',
                                subtitle: '24 éléments',
                              ),
                              const Divider(height: 1),
                              _buildMenuItem(
                                icon: Icons.music_note,
                                title: 'Ma bibliothèque musicale',
                                subtitle: '45 titres',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Paramètres Section
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Paramètres',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              _buildMenuItem(
                                icon: Icons.person_outline,
                                title: 'Modifier le profil',
                              ),
                              const Divider(height: 1),
                              _buildMenuItem(
                                icon: Icons.notifications_outlined,
                                title: 'Notifications',
                                trailing: Switch(
                                  value: true,
                                  onChanged: (value) {},
                                  activeTrackColor: const Color(0xFF6366F1),
                                ),
                              ),
                              const Divider(height: 1),
                              _buildMenuItem(
                                icon: Icons.security,
                                title: 'Confidentialité et sécurité',
                              ),
                              const Divider(height: 1),
                              _buildMenuItem(
                                icon: Icons.language,
                                title: 'Langue',
                                subtitle: 'Français',
                              ),
                              const Divider(height: 1),
                              _buildMenuItem(
                                icon: Icons.help_outline,
                                title: 'Aide et support',
                              ),
                              const Divider(height: 1),
                              _buildMenuItem(
                                icon: Icons.info_outline,
                                title: 'À propos',
                                subtitle: 'Version 1.0.0',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Logout Button
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {},
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.logout,
                                  color: Colors.red[600],
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Se déconnecter',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.red[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF6366F1),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF6B7280),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF6366F1).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: const Color(0xFF6366F1),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null)
                trailing
              else
                const Icon(
                  Icons.chevron_right,
                  color: Color(0xFF9CA3AF),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
