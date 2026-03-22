import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:just_audio/just_audio.dart';

import '../../../data/models/chat_model.dart';
import '../controllers/chat_controller.dart';

class ChatView extends GetView<ChatController> {
  const ChatView({super.key});

  @override
  Widget build(BuildContext context) {
    final pendingRoomId = controller.consumePendingRouteRoomId();

    if (pendingRoomId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final matchingRooms =
            controller.rooms.where((room) => room.id == pendingRoomId).toList();
        if (matchingRooms.isNotEmpty) {
          await _openRoom(context, matchingRooms.first);
          return;
        }

        final opened = await controller.openRoom(pendingRoomId);
        if (!opened || !context.mounted) return;

        final currentRoom = controller.currentRoom.value;
        if (currentRoom != null) {
          await _showRoomSheet(context, currentRoom);
        }
      });
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        title: const Text('Messages'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateGroupSheet(context),
        backgroundColor: const Color(0xFF2563EB),
        icon: const Icon(Icons.group_add_outlined, color: Colors.white),
        label: const Text(
          'Créer un groupe',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: controller.roomSearchController,
              onChanged: controller.updateRoomSearch,
              decoration: InputDecoration(
                hintText: 'Rechercher un groupe, un membre ou un message...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: Obx(() {
                  if (controller.roomSearchQuery.value.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return IconButton(
                    onPressed: controller.clearRoomSearch,
                    icon: const Icon(Icons.close),
                  );
                }),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFF2563EB)),
                ),
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.rooms.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.rooms.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Aucune salle disponible. Creez un groupe pour commencer.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }

              if (controller.visibleRooms.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Aucun salon ne correspond a votre recherche.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  final churchId = controller.currentChurchId;
                  if (churchId != null && churchId.isNotEmpty) {
                    await controller.loadRooms(churchId);
                    await controller.loadChurchMembers(churchId);
                  }
                },
                child: ListView.separated(
                  itemCount: controller.visibleRooms.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final room = controller.visibleRooms[index];
                    final lastMessage = room.messages.isNotEmpty
                        ? room.messages.last.message
                        : (room.lastMessage?.trim().isNotEmpty == true
                            ? room.lastMessage!
                            : 'Aucun message');
                    final subtitleParts = <String>[
                      room.roomTypeDisplay ?? room.roomType,
                      '${room.membersCount} membre${room.membersCount > 1 ? 's' : ''}',
                    ];

                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: room.roomType == 'CUSTOM'
                            ? const Color(0xFFDBEAFE)
                            : const Color(0xFFEEF2FF),
                        backgroundImage:
                            room.avatarUrl?.trim().isNotEmpty == true
                                ? NetworkImage(room.avatarUrl!)
                                : null,
                        child: room.avatarUrl?.trim().isNotEmpty == true
                            ? null
                            : Icon(
                                room.roomType == 'CUSTOM'
                                    ? Icons.groups
                                    : Icons.forum,
                                color: room.roomType == 'CUSTOM'
                                    ? const Color(0xFF2563EB)
                                    : const Color(0xFF6366F1),
                              ),
                      ),
                      title: Text(
                        room.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            subtitleParts.join(' • '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            lastMessage,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                      onTap: controller.isLoading.value
                          ? null
                          : () => _openRoom(context, room),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Future<void> _openRoom(BuildContext context, ChatRoomModel room) async {
    final opened = await controller.openRoom(room.id);
    if (!opened) return;
    if (!context.mounted) return;

    await _showRoomSheet(context, room);
  }

  Future<void> _showRoomSheet(BuildContext context, ChatRoomModel room) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (_) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.88,
            child: Column(
              children: [
                Obx(() {
                  final currentRoom = controller.currentRoom.value;
                  final members =
                      currentRoom?.membersList ?? const <ChatMember>[];
                  return Column(
                    children: [
                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFFDBEAFE),
                          backgroundImage:
                              currentRoom?.avatarUrl?.trim().isNotEmpty == true
                                  ? NetworkImage(currentRoom!.avatarUrl!)
                                  : null,
                          child:
                              currentRoom?.avatarUrl?.trim().isNotEmpty == true
                                  ? null
                                  : const Icon(Icons.groups),
                        ),
                        title: Text(
                          currentRoom?.displayName ?? room.displayName,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          [
                            if (currentRoom?.description.trim().isNotEmpty ==
                                true)
                              currentRoom!.description.trim(),
                            if (currentRoom?.onlyAdminsCanSend == true)
                              'Seuls les admins peuvent ecrire',
                            controller.isConnected.value
                                ? 'Connecté en direct'
                                : 'Connexion en direct indisponible',
                          ].join(' • '),
                        ),
                        trailing: Wrap(
                          spacing: 4,
                          children: [
                            if (controller.canManageCurrentRoom)
                              IconButton(
                                onPressed: () =>
                                    _showManageMembersSheet(context),
                                icon: const Icon(Icons.group_outlined),
                                tooltip: 'Gerer les membres',
                              ),
                            if (currentRoom?.roomType == 'CUSTOM')
                              IconButton(
                                onPressed: () =>
                                    _showGroupSettingsSheet(context),
                                icon: const Icon(Icons.more_vert),
                                tooltip: 'Parametres du groupe',
                              ),
                          ],
                        ),
                      ),
                      if (members.isNotEmpty)
                        SizedBox(
                          height: 56,
                          child: ListView.separated(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            scrollDirection: Axis.horizontal,
                            itemCount: members.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              final member = members[index];
                              return Chip(
                                avatar: CircleAvatar(
                                  backgroundColor: const Color(0xFFDBEAFE),
                                  child: Text(
                                    _initials(member.name),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF1D4ED8),
                                    ),
                                  ),
                                ),
                                label: Text(member.name),
                              );
                            },
                          ),
                        ),
                    ],
                  );
                }),
                const Divider(height: 1),
                Expanded(
                  child: Obx(() {
                    final messages = controller.messages;
                    if (messages.isEmpty) {
                      return const Center(child: Text('Aucun message'));
                    }
                    return ListView.builder(
                      controller: controller.scrollController,
                      padding: const EdgeInsets.all(12),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final msg = messages[index];
                        final isMine = msg.userId == controller.currentUserId;
                        return Align(
                          alignment: isMine
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: GestureDetector(
                            onLongPress: () =>
                                _showMessageActions(context, msg),
                            child: Container(
                              constraints: BoxConstraints(
                                maxWidth:
                                    MediaQuery.of(context).size.width * 0.78,
                              ),
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isMine
                                    ? const Color(0xFFDBEAFE)
                                    : const Color(0xFFF3F4F6),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isMine
                                        ? 'Vous'
                                        : (msg.userName ?? 'Utilisateur'),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: isMine
                                          ? const Color(0xFF1D4ED8)
                                          : const Color(0xFF4B5563),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  if (msg.replyToPreview != null) ...[
                                    _ReplyPreviewBox(
                                      preview: msg.replyToPreview!,
                                    ),
                                    const SizedBox(height: 6),
                                  ],
                                  if (msg.message.trim().isNotEmpty)
                                    Text(msg.message),
                                  if (msg.imageUrl?.trim().isNotEmpty ==
                                      true) ...[
                                    const SizedBox(height: 8),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.network(
                                        msg.imageUrl!,
                                        width: 220,
                                        height: 180,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Container(
                                          width: 220,
                                          height: 120,
                                          alignment: Alignment.center,
                                          color: const Color(0xFFE5E7EB),
                                          child: const Icon(
                                            Icons.broken_image_outlined,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                  if (msg.audioUrl?.trim().isNotEmpty ==
                                      true) ...[
                                    const SizedBox(height: 8),
                                    _AudioMessageTile(audioUrl: msg.audioUrl!),
                                  ],
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        _buildMetaLabel(msg),
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Color(0xFF6B7280),
                                        ),
                                      ),
                                      if (isMine) ...[
                                        const SizedBox(width: 6),
                                        Icon(
                                          msg.readCount > 0
                                              ? Icons.done_all
                                              : Icons.done,
                                          size: 14,
                                          color: msg.readCount > 0
                                              ? const Color(0xFF2563EB)
                                              : const Color(0xFF6B7280),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  }),
                ),
                const Divider(height: 1),
                Obx(() {
                  final reply = controller.replyingTo.value;
                  if (reply == null) return const SizedBox.shrink();
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                    child: Card(
                      child: ListTile(
                        dense: true,
                        leading: const Icon(Icons.reply_outlined),
                        title: Text(
                          reply.userName?.trim().isNotEmpty == true
                              ? reply.userName!
                              : 'Message',
                        ),
                        subtitle: Text(
                          _replyLabel(reply),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: IconButton(
                          onPressed: controller.cancelReply,
                          icon: const Icon(Icons.close),
                        ),
                      ),
                    ),
                  );
                }),
                Obx(() {
                  final imagePath = controller.pendingImagePath.value;
                  final audioPath = controller.pendingAudioPath.value;
                  if (imagePath == null && audioPath == null) {
                    return const SizedBox.shrink();
                  }
                  final label = imagePath != null
                      ? imagePath.split('/').last
                      : audioPath!.split('/').last;
                  final icon = imagePath != null
                      ? Icons.image_outlined
                      : Icons.audiotrack_outlined;
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                    child: Wrap(
                      children: [
                        Chip(
                          avatar: Icon(icon, size: 18),
                          label: Text(label),
                          onDeleted: controller.clearPendingAttachment,
                        ),
                      ],
                    ),
                  );
                }),
                Padding(
                  padding: EdgeInsets.only(
                    left: 12,
                    right: 12,
                    top: 8,
                    bottom: MediaQuery.of(context).viewInsets.bottom + 8,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: controller.messageController,
                          enabled: controller.canCurrentUserSendMessage,
                          decoration: InputDecoration(
                            hintText: controller.canCurrentUserSendMessage
                                ? 'Votre message...'
                                : 'Seuls les admins peuvent envoyer des messages',
                            border: const OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: controller.canCurrentUserSendMessage
                            ? controller.pickImageAttachment
                            : null,
                        icon: const Icon(Icons.image_outlined),
                      ),
                      IconButton(
                        onPressed: controller.canCurrentUserSendMessage
                            ? controller.pickAudioAttachment
                            : null,
                        icon: const Icon(Icons.audiotrack_outlined),
                      ),
                      Obx(
                        () => IconButton(
                          onPressed: controller.isSending.value ||
                                  !controller.canCurrentUserSendMessage
                              ? null
                              : controller.sendMessage,
                          icon: const Icon(Icons.send),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showCreateGroupSheet(BuildContext context) async {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    final avatarController = TextEditingController();
    final selectedIds = <String>{}.obs;
    final onlyAdminsCanSend = false.obs;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 16,
            ),
            child: SizedBox(
              height: MediaQuery.of(sheetContext).size.height * 0.82,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Créer un groupe',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nom du groupe',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descriptionController,
                    minLines: 2,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: avatarController,
                    decoration: const InputDecoration(
                      labelText: 'URL photo du groupe',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Obx(
                    () => SwitchListTile(
                      value: onlyAdminsCanSend.value,
                      onChanged: (value) => onlyAdminsCanSend.value = value,
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Seuls les admins ecrivent'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Inviter des membres',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Obx(() {
                      final members = controller.churchMembers;
                      if (members.isEmpty) {
                        return const Center(
                          child:
                              Text('Aucun membre disponible pour le moment.'),
                        );
                      }
                      return ListView.separated(
                        itemCount: members.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final member = members[index];
                          final isSelected = selectedIds.contains(member.id);
                          return CheckboxListTile(
                            value: isSelected,
                            onChanged: (_) {
                              if (isSelected) {
                                selectedIds.remove(member.id);
                              } else {
                                selectedIds.add(member.id);
                              }
                            },
                            title: Text(
                              member.name.isEmpty
                                  ? member.phoneNumber
                                  : member.name,
                            ),
                            subtitle: Text(member.phoneNumber),
                            controlAffinity: ListTileControlAffinity.leading,
                          );
                        },
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: Obx(
                      () => ElevatedButton(
                        onPressed: controller.isCreatingGroup.value
                            ? null
                            : () async {
                                final name = nameController.text.trim();
                                if (name.isEmpty) {
                                  Get.snackbar(
                                    'Nom requis',
                                    'Entrez le nom du groupe.',
                                    snackPosition: SnackPosition.BOTTOM,
                                  );
                                  return;
                                }

                                await controller.createCustomRoom(
                                  name: name,
                                  description: descriptionController.text,
                                  avatarUrl: avatarController.text,
                                  onlyAdminsCanSend: onlyAdminsCanSend.value,
                                  memberIds: selectedIds.toList(),
                                );
                                if (sheetContext.mounted) {
                                  Navigator.of(sheetContext).pop();
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2563EB),
                        ),
                        child: controller.isCreatingGroup.value
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Créer le groupe',
                                style: TextStyle(color: Colors.white),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    nameController.dispose();
    descriptionController.dispose();
    avatarController.dispose();
  }

  Future<void> _showManageMembersSheet(BuildContext context) async {
    final room = controller.currentRoom.value;
    if (room == null) return;
    final selectedToAdd = <String>{}.obs;
    final selectedToRemove = <String>{}.obs;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              height: MediaQuery.of(sheetContext).size.height * 0.82,
              child: Obx(() {
                final refreshedRoom = controller.currentRoom.value ?? room;
                final currentMemberIds =
                    refreshedRoom.membersList.map((item) => item.id).toSet();
                final availableMembers = controller.churchMembers
                    .where((member) => !currentMemberIds.contains(member.id))
                    .toList();
                final removableMembers = refreshedRoom.membersList
                    .where((member) => member.id != controller.currentUserId)
                    .toList();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Gérer ${refreshedRoom.displayName}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Ajouter des membres',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView(
                        children: [
                          if (availableMembers.isEmpty)
                            const Padding(
                              padding: EdgeInsets.only(bottom: 16),
                              child: Text(
                                  'Tous les membres disponibles sont déjà dans le groupe.'),
                            )
                          else
                            ...availableMembers.map(
                              (member) => CheckboxListTile(
                                value: selectedToAdd.contains(member.id),
                                onChanged: (_) {
                                  if (selectedToAdd.contains(member.id)) {
                                    selectedToAdd.remove(member.id);
                                  } else {
                                    selectedToAdd.add(member.id);
                                  }
                                },
                                title: Text(
                                  member.name.isEmpty
                                      ? member.phoneNumber
                                      : member.name,
                                ),
                                subtitle: Text(member.phoneNumber),
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                              ),
                            ),
                          const Divider(height: 24),
                          const Text(
                            'Retirer des membres',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          if (removableMembers.isEmpty)
                            const Text('Aucun membre à retirer.')
                          else
                            ...removableMembers.map(
                              (member) => CheckboxListTile(
                                value: selectedToRemove.contains(member.id),
                                onChanged: (_) {
                                  if (selectedToRemove.contains(member.id)) {
                                    selectedToRemove.remove(member.id);
                                  } else {
                                    selectedToRemove.add(member.id);
                                  }
                                },
                                title: Text(member.name),
                                subtitle: Text(member.phoneNumber ?? ''),
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: selectedToRemove.isEmpty
                                ? null
                                : () async {
                                    await controller
                                        .removeMembersFromCurrentRoom(
                                      selectedToRemove.toList(),
                                    );
                                    if (sheetContext.mounted) {
                                      Navigator.of(sheetContext).pop();
                                    }
                                  },
                            child: const Text('Retirer'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: selectedToAdd.isEmpty
                                ? null
                                : () async {
                                    await controller.addMembersToCurrentRoom(
                                      selectedToAdd.toList(),
                                    );
                                    if (sheetContext.mounted) {
                                      Navigator.of(sheetContext).pop();
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2563EB),
                            ),
                            child: const Text(
                              'Ajouter',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              }),
            ),
          ),
        );
      },
    );
  }

  Future<void> _showMessageActions(
    BuildContext context,
    ChatMessageModel message,
  ) async {
    if (!controller.canCurrentUserSendMessage &&
        !controller.canEditMessage(message) &&
        !controller.canDeleteMessage(message)) {
      return;
    }

    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      builder: (sheetContext) {
        return SafeArea(
          child: Wrap(
            children: [
              if (controller.canCurrentUserSendMessage)
                ListTile(
                  leading: const Icon(Icons.reply_outlined),
                  title: const Text('Repondre'),
                  onTap: () {
                    controller.startReply(message);
                    Navigator.of(sheetContext).pop();
                  },
                ),
              if (controller.canEditMessage(message))
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: const Text('Modifier'),
                  onTap: () async {
                    Navigator.of(sheetContext).pop();
                    await _showEditMessageSheet(context, message);
                  },
                ),
              if (controller.canDeleteMessage(message))
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: Colors.red),
                  title: const Text(
                    'Supprimer',
                    style: TextStyle(color: Colors.red),
                  ),
                  onTap: () async {
                    Navigator.of(sheetContext).pop();
                    await controller.removeMessage(message.id);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showEditMessageSheet(
    BuildContext context,
    ChatMessageModel message,
  ) async {
    final textController = TextEditingController(text: message.message);
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              MediaQuery.of(sheetContext).viewInsets.bottom + 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Modifier le message',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: textController,
                  minLines: 2,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Votre message',
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      final value = textController.text.trim();
                      if (value.isEmpty) {
                        Get.snackbar(
                          'Message requis',
                          'Le texte ne peut pas etre vide.',
                          snackPosition: SnackPosition.BOTTOM,
                        );
                        return;
                      }
                      await controller.editMessage(message.id, value);
                      if (sheetContext.mounted) {
                        Navigator.of(sheetContext).pop();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                    ),
                    child: const Text(
                      'Enregistrer',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    textController.dispose();
  }

  Future<void> _showGroupSettingsSheet(BuildContext context) async {
    final room = controller.currentRoom.value;
    if (room == null) return;
    final nameController = TextEditingController(text: room.displayName);
    final descriptionController = TextEditingController(text: room.description);
    final avatarController = TextEditingController(text: room.avatarUrl ?? '');
    final onlyAdminsCanSend = room.onlyAdminsCanSend.obs;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              MediaQuery.of(sheetContext).viewInsets.bottom + 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Parametres du groupe',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                if (controller.canManageCurrentRoom) ...[
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nom du groupe',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descriptionController,
                    minLines: 2,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: avatarController,
                    decoration: const InputDecoration(
                      labelText: 'URL photo du groupe',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Obx(
                    () => SwitchListTile(
                      value: onlyAdminsCanSend.value,
                      onChanged: (value) => onlyAdminsCanSend.value = value,
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Seuls les admins ecrivent'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Obx(
                    () => SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: controller.isUpdatingGroup.value
                            ? null
                            : () async {
                                final value = nameController.text.trim();
                                if (value.isEmpty) {
                                  Get.snackbar(
                                    'Nom requis',
                                    'Entrez un nom de groupe valide.',
                                    snackPosition: SnackPosition.BOTTOM,
                                  );
                                  return;
                                }
                                await controller.updateCurrentRoomSettings(
                                  name: value,
                                  description: descriptionController.text,
                                  avatarUrl: avatarController.text,
                                  onlyAdminsCanSend: onlyAdminsCanSend.value,
                                );
                                if (sheetContext.mounted) {
                                  Navigator.of(sheetContext).pop();
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2563EB),
                        ),
                        child: controller.isUpdatingGroup.value
                            ? const SizedBox(
                                width: 18,
                                height: 18,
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
                  const SizedBox(height: 8),
                ],
                if (controller.canCurrentUserLeaveRoom)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () async {
                        if (sheetContext.mounted) {
                          Navigator.of(sheetContext).pop();
                        }
                        await controller.leaveCurrentRoom();
                      },
                      child: const Text('Quitter le groupe'),
                    ),
                  ),
                if (controller.canManageCurrentRoom)
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () async {
                        if (sheetContext.mounted) {
                          Navigator.of(sheetContext).pop();
                        }
                        await controller.deleteCurrentRoom();
                      },
                      child: const Text(
                        'Supprimer le groupe',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );

    nameController.dispose();
    descriptionController.dispose();
    avatarController.dispose();
  }

  String _initials(String value) {
    final parts = value.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
        .toUpperCase();
  }

  String _formatMessageTime(DateTime date) {
    final time = TimeOfDay.fromDateTime(date);
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _buildMetaLabel(ChatMessageModel message) {
    final time = _formatMessageTime(message.createdAt);
    if (message.editedAt != null) {
      return '$time • modifie';
    }
    return time;
  }

  String _replyLabel(ChatMessageModel message) {
    if (message.message.trim().isNotEmpty) {
      return message.message.trim();
    }
    if (message.imageUrl?.trim().isNotEmpty == true) {
      return 'Image';
    }
    if (message.audioUrl?.trim().isNotEmpty == true) {
      return 'Audio';
    }
    return 'Message';
  }
}

class _AudioMessageTile extends StatefulWidget {
  final String audioUrl;

  const _AudioMessageTile({required this.audioUrl});

  @override
  State<_AudioMessageTile> createState() => _AudioMessageTileState();
}

class _AudioMessageTileState extends State<_AudioMessageTile> {
  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _player.playerStateStream.listen((state) {
      if (!mounted) return;
      setState(() {
        _isPlaying = state.playing;
      });
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_isPlaying) {
      await _player.pause();
      return;
    }
    await _player.setUrl(widget.audioUrl);
    await _player.play();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _toggle,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_isPlaying ? Icons.pause_circle : Icons.play_circle),
            const SizedBox(width: 8),
            const Text('Message audio'),
          ],
        ),
      ),
    );
  }
}

class _ReplyPreviewBox extends StatelessWidget {
  final ChatReplyPreview preview;

  const _ReplyPreviewBox({required this.preview});

  @override
  Widget build(BuildContext context) {
    final label = preview.message.trim().isNotEmpty
        ? preview.message.trim()
        : (preview.imageUrl?.trim().isNotEmpty == true
            ? 'Image'
            : (preview.audioUrl?.trim().isNotEmpty == true
                ? 'Audio'
                : 'Message'));
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: const Border(
          left: BorderSide(color: Color(0xFF2563EB), width: 3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            preview.userName?.trim().isNotEmpty == true
                ? preview.userName!
                : 'Message',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}
