import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/notification_preferences_model.dart';
import '../controllers/profile_controller.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        title: const Text('Profil'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.user.value == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final user = controller.user.value;
        if (user == null) {
          return const Center(child: Text('Impossible de charger le profil'));
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Obx(() {
                        final selectedImagePath =
                            controller.selectedImagePath.value;
                        final remoteImage = user.pictureUrl;
                        final ImageProvider<Object>? avatarImage =
                            selectedImagePath != null
                                ? FileImage(File(selectedImagePath))
                                : (remoteImage != null && remoteImage.isNotEmpty
                                    ? NetworkImage(remoteImage)
                                    : null);
                        return CircleAvatar(
                          radius: 30,
                          backgroundColor: const Color(0xFFEEF2FF),
                          backgroundImage: avatarImage,
                          child: selectedImagePath == null &&
                                  (remoteImage == null || remoteImage.isEmpty)
                              ? const Icon(
                                  Icons.person,
                                  color: Color(0xFF6366F1),
                                )
                              : null,
                        );
                      }),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.name.isEmpty ? 'Utilisateur' : user.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              user.phoneNumber,
                              style: const TextStyle(color: Color(0xFF6B7280)),
                            ),
                            Text(
                              controller.roleDisplay,
                              style: const TextStyle(
                                color: Color(0xFF6366F1),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (controller.isMyProfile.value)
                        TextButton.icon(
                          onPressed: controller.pickProfileImage,
                          icon: const Icon(Icons.photo_camera_outlined),
                          label: const Text('Photo'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildInput(
              'Nom',
              controller.nameController,
              readOnly: !controller.isMyProfile.value,
            ),
            const SizedBox(height: 12),
            _buildInput(
              'Email',
              controller.emailController,
              keyboardType: TextInputType.emailAddress,
              readOnly: !controller.isMyProfile.value,
            ),
            const SizedBox(height: 12),
            _buildInput(
              'Ville',
              controller.cityController,
              readOnly: !controller.isMyProfile.value,
            ),
            const SizedBox(height: 12),
            _buildInput(
              'Pays',
              controller.countryController,
              readOnly: !controller.isMyProfile.value,
            ),
            const SizedBox(height: 12),
            _buildInput(
              'Adresse',
              controller.addressController,
              maxLines: 2,
              readOnly: !controller.isMyProfile.value,
            ),
            const SizedBox(height: 12),
            _buildInput(
              'URL photo (optionnel)',
              controller.pictureUrlController,
              readOnly: !controller.isMyProfile.value,
            ),
            if (controller.isMyProfile.value) ...[
              const SizedBox(height: 20),
              SizedBox(
                height: 48,
                child: Obx(
                  () => ElevatedButton(
                    onPressed: controller.isSaving.value
                        ? null
                        : controller.saveProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6366F1),
                    ),
                    child: controller.isSaving.value
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Enregistrer',
                            style: TextStyle(color: Colors.white),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _buildNotificationPreferencesCard(
                controller.notificationPreferences.value,
                controller.isSavingNotificationPreferences.value,
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 48,
                child: OutlinedButton(
                  onPressed: controller.logout,
                  child: const Text('Se déconnecter'),
                ),
              ),
            ],
          ],
        );
      }),
    );
  }

  Widget _buildInput(
    String label,
    TextEditingController input, {
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    bool readOnly = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: input,
          readOnly: readOnly,
          keyboardType: keyboardType,
          maxLines: maxLines,
          decoration: const InputDecoration(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(),
            isDense: true,
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationPreferencesCard(
    NotificationPreferencesModel preferences,
    bool isSaving,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Notifications',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          const Text(
            'Choisissez les alertes in-app que vous souhaitez recevoir.',
            style: TextStyle(color: Color(0xFF6B7280)),
          ),
          if (isSaving) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(minHeight: 3),
          ],
          const SizedBox(height: 8),
          _buildNotificationTile(
            title: 'Generales',
            subtitle: 'Compte, informations importantes et confirmations.',
            value: preferences.general,
            onChanged: isSaving
                ? null
                : (value) =>
                    controller.updateNotificationPreference('general', value),
          ),
          _buildNotificationTile(
            title: 'Contenus',
            subtitle: 'Nouveaux contenus, publications et evenements.',
            value: preferences.content,
            onChanged: isSaving
                ? null
                : (value) =>
                    controller.updateNotificationPreference('content', value),
          ),
          _buildNotificationTile(
            title: 'Social',
            subtitle: 'Likes, commentaires, partages et temoignages.',
            value: preferences.social,
            onChanged: isSaving
                ? null
                : (value) =>
                    controller.updateNotificationPreference('social', value),
          ),
          _buildNotificationTile(
            title: 'Chat',
            subtitle: 'Nouveaux messages, groupes et mises a jour.',
            value: preferences.chat,
            onChanged: isSaving
                ? null
                : (value) =>
                    controller.updateNotificationPreference('chat', value),
          ),
          _buildNotificationTile(
            title: 'Dons',
            subtitle: 'Recus et confirmations lies aux dons.',
            value: preferences.donation,
            onChanged: isSaving
                ? null
                : (value) => controller.updateNotificationPreference(
                      'donation',
                      value,
                    ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool>? onChanged,
  }) {
    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: Color(0xFF6B7280)),
      ),
      value: value,
      onChanged: onChanged,
      activeColor: const Color(0xFF6366F1),
    );
  }
}
