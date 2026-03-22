import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../../../core/values/app_values.dart';
import '../../../core/utils/app_config.dart';
import '../../../data/demo/demo_data.dart';
import '../../../data/models/chat_model.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/feature_repositories.dart';
import '../../../data/repositories/church_repository.dart';
import '../../../data/services/cache_service.dart';
import '../../../data/services/session_service.dart';
import '../../../data/services/storage_service.dart';

class ChatController extends GetxController {
  final ChatRepository _chatRepo = ChatRepository();
  final ChurchRepository _churchRepo = ChurchRepository();
  final StorageService _storage = Get.find<StorageService>();
  final SessionService _session = Get.find<SessionService>();
  final CacheService _cache = Get.find<CacheService>();
  final AppConfig _config = AppConfig();

  // Data
  final RxList<ChatRoomModel> rooms = <ChatRoomModel>[].obs;
  final Rx<ChatRoomModel?> currentRoom = Rx<ChatRoomModel?>(null);
  final RxList<ChatMessageModel> messages = <ChatMessageModel>[].obs;
  final RxList<UserModel> churchMembers = <UserModel>[].obs;
  final roomSearchController = TextEditingController();
  final RxString roomSearchQuery = ''.obs;

  // WebSocket & Polling
  WebSocketChannel? _channel;
  final RxBool isConnected = false.obs;
  Timer? _pollingTimer;

  // Loading
  final RxBool isLoading = false.obs;
  final RxBool isSending = false.obs;
  final RxBool isCreatingGroup = false.obs;
  final RxBool isUpdatingGroup = false.obs;
  bool _isOpeningRoom = false;
  Worker? _churchWorker;
  String? _lastHandledRouteRoomId;

  // Input
  final messageController = TextEditingController();
  final scrollController = ScrollController();
  final RxnString pendingImagePath = RxnString();
  final RxnString pendingAudioPath = RxnString();
  final Rx<ChatMessageModel?> replyingTo = Rx<ChatMessageModel?>(null);

  String? get currentChurchId => _session.currentChurchId.value;
  String? get currentUserId => _session.currentUser.value?.id;
  bool get canManageCurrentRoom {
    final room = currentRoom.value;
    if (room == null) return false;
    final userId = currentUserId;
    if (userId == null || userId.isEmpty) return false;
    return room.createdById == userId ||
        _session.currentUser.value?.isAdmin == true;
  }

  bool get canCurrentUserLeaveRoom {
    final room = currentRoom.value;
    if (room == null) return false;
    return room.roomType == 'CUSTOM' &&
        room.createdById != currentUserId &&
        room.membersList.any((member) => member.id == currentUserId);
  }

  bool get canCurrentUserSendMessage {
    final room = currentRoom.value;
    if (room == null) return false;
    if (!room.onlyAdminsCanSend) return true;
    return canManageCurrentRoom;
  }

  bool canEditMessage(ChatMessageModel message) {
    return message.userId == currentUserId;
  }

  bool canDeleteMessage(ChatMessageModel message) {
    return message.userId == currentUserId || canManageCurrentRoom;
  }

  List<ChatRoomModel> get visibleRooms {
    final query = roomSearchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return rooms;

    return rooms.where((room) {
      final haystacks = <String>[
        room.displayName,
        room.description,
        room.roomTypeDisplay ?? '',
        room.commissionName ?? '',
        room.lastMessage ?? '',
        ...room.membersList.map((member) => member.name),
      ];
      return haystacks.any((value) => value.toLowerCase().contains(query));
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    _churchWorker = ever<String?>(_session.currentChurchId, (churchId) {
      if (churchId == null || churchId.isEmpty) {
        rooms.clear();
        currentRoom.value = null;
        messages.clear();
        churchMembers.clear();
        return;
      }
      loadRooms(churchId);
      loadChurchMembers(churchId);
    });
    final churchId = currentChurchId;
    if (churchId != null && churchId.isNotEmpty) {
      loadRooms(churchId);
      loadChurchMembers(churchId);
    }
  }

  @override
  void onClose() {
    _churchWorker?.dispose();
    messageController.dispose();
    roomSearchController.dispose();
    scrollController.dispose();
    _pollingTimer?.cancel();
    _disconnectWebSocket();
    super.onClose();
  }

  String? consumePendingRouteRoomId() {
    final args = Get.arguments;
    if (args is! Map) return null;
    final roomId = args['roomId']?.toString().trim() ?? '';
    if (roomId.isEmpty || roomId == _lastHandledRouteRoomId) {
      return null;
    }
    _lastHandledRouteRoomId = roomId;
    return roomId;
  }

  void updateRoomSearch(String value) {
    roomSearchQuery.value = value.trim();
  }

  void clearRoomSearch() {
    roomSearchController.clear();
    roomSearchQuery.value = '';
  }

  /// Load chat rooms for a church
  Future<void> loadRooms(String churchId) async {
    if (_config.isDemoMode) {
      rooms.value = DemoData.demoChatRooms();
      return;
    }

    final cachedPayload = _cache.readMap(
      AppValues.cacheChatRooms,
      scope: churchId,
      allowStale: false,
    );
    if (cachedPayload != null && cachedPayload['results'] is List) {
      rooms.value = (cachedPayload['results'] as List)
          .whereType<Map<String, dynamic>>()
          .map(ChatRoomModel.fromJson)
          .toList();
    }

    try {
      isLoading.value = true;
      final payload = await _chatRepo.getChatRoomsPayload(churchId);
      rooms.value = payload.map(ChatRoomModel.fromJson).toList();
      await _cache.saveMap(
        AppValues.cacheChatRooms,
        {'results': payload},
        scope: churchId,
        ttlSeconds: AppValues.shortCacheDuration,
      );
    } catch (e) {
      debugPrint('Error loading rooms: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadChurchMembers(String churchId, {String? search}) async {
    if (_config.isDemoMode) {
      final query = (search ?? '').trim().toLowerCase();
      churchMembers.value = DemoData.demoMembers().where((member) {
        if (query.isEmpty) return true;
        return member.name.toLowerCase().contains(query) ||
            member.phoneNumber.toLowerCase().contains(query);
      }).toList();
      return;
    }
    try {
      final members = await _churchRepo.getChurchMembers(
        churchId,
        search: search,
      );
      churchMembers.value = members;
    } catch (e) {
      debugPrint('Error loading church members: $e');
    }
  }

  /// Open a chat room
  Future<bool> openRoom(String roomId) async {
    if (_isOpeningRoom) return false;

    try {
      _isOpeningRoom = true;
      isLoading.value = true;

      if (_config.isDemoMode) {
        currentRoom.value = rooms.firstWhereOrNull((room) => room.id == roomId);
        messages.value = DemoData.demoMessages(roomId);
        await _persistRoomMessages(roomId);
        _scrollToBottom();
        return currentRoom.value != null;
      }

      // Load room details
      currentRoom.value = await _chatRepo.getRoomDetail(roomId);

      final cachedPayload = _cache.readMap(
        AppValues.cacheChatMessages,
        scope: roomId,
        allowStale: false,
      );
      if (cachedPayload != null && cachedPayload['results'] is List) {
        messages.value = (cachedPayload['results'] as List)
            .whereType<Map<String, dynamic>>()
            .map(ChatMessageModel.fromJson)
            .toList();
      }

      // Load messages
      final roomMessagePayload = await _chatRepo.getRoomMessagesPayload(roomId);
      messages.value =
          roomMessagePayload.map(ChatMessageModel.fromJson).toList();
      await markCurrentRoomMessagesRead();
      await _cache.saveMap(
        AppValues.cacheChatMessages,
        {'results': roomMessagePayload},
        scope: roomId,
        ttlSeconds: AppValues.shortCacheDuration,
      );

      // Connect WebSocket for real-time updates
      await _connectWebSocket(roomId);

      // Start Polling Timer
      _startPolling(roomId);

      // Scroll to bottom
      _scrollToBottom();
      return true;
    } catch (e) {
      debugPrint('Error opening room: $e');
      return false;
    } finally {
      isLoading.value = false;
      _isOpeningRoom = false;
    }
  }

  /// Send a message
  Future<void> sendMessage() async {
    final text = messageController.text.trim();
    final imagePath = pendingImagePath.value;
    final audioPath = pendingAudioPath.value;
    final replyTarget = replyingTo.value;
    if ((text.isEmpty && imagePath == null && audioPath == null) ||
        currentRoom.value == null) {
      return;
    }

    try {
      isSending.value = true;
      messageController.clear();
      final currentImagePath = imagePath;
      final currentAudioPath = audioPath;
      final currentReplyTarget = replyTarget;
      pendingImagePath.value = null;
      pendingAudioPath.value = null;
      replyingTo.value = null;

      if (_config.isDemoMode) {
        final localMessage = ChatMessageModel(
          id: 'msg-${DateTime.now().millisecondsSinceEpoch}',
          userId: currentUserId,
          userName: _session.currentUser.value?.name ?? 'Demo',
          message: text,
          replyToId: currentReplyTarget?.id,
          replyToPreview: currentReplyTarget == null
              ? null
              : ChatReplyPreview(
                  id: currentReplyTarget.id,
                  userName: currentReplyTarget.userName,
                  message: currentReplyTarget.message,
                  imageUrl: currentReplyTarget.imageUrl,
                  audioUrl: currentReplyTarget.audioUrl,
                ),
          imageUrl: currentImagePath,
          audioUrl: currentAudioPath,
          createdAt: DateTime.now(),
          isRead: true,
          readCount: 1,
        );
        messages.add(localMessage);
        await _persistRoomMessages(currentRoom.value!.id);
        _scrollToBottom();
        return;
      }

      if (currentImagePath == null &&
          currentAudioPath == null &&
          _channel != null &&
          isConnected.value) {
        // Primary path: WebSocket handles persistence + broadcast.
        _channel!.sink.add(
          jsonEncode({
            'message': text,
            if (currentReplyTarget != null) 'reply_to': currentReplyTarget.id,
          }),
        );
      } else {
        // Fallback path: API send, then backend broadcasts to websocket group.
        final newMessage =
            (currentImagePath != null || currentAudioPath != null)
                ? await _chatRepo.sendMediaMessage(
                    currentRoom.value!.id,
                    message: text,
                    filePath: currentImagePath ?? currentAudioPath,
                    replyToId: currentReplyTarget?.id,
                  )
                : await _chatRepo.sendMessage(currentRoom.value!.id, {
                    'message': text,
                    if (currentReplyTarget != null)
                      'reply_to': currentReplyTarget.id,
                  });
        if (!messages.any((m) => m.id == newMessage.id)) {
          messages.add(newMessage);
          await _persistRoomMessages(currentRoom.value!.id);
        }
      }

      _scrollToBottom();
    } catch (e) {
      debugPrint('Error sending message: $e');
      Get.snackbar(
        'Erreur',
        'Impossible d\'envoyer le message',
        snackPosition: SnackPosition.BOTTOM,
      );
      pendingImagePath.value ??= imagePath;
      pendingAudioPath.value ??= audioPath;
      replyingTo.value ??= replyTarget;
    } finally {
      isSending.value = false;
    }
  }

  Future<void> pickImageAttachment() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;
    pendingImagePath.value = file.path;
    pendingAudioPath.value = null;
  }

  Future<void> pickAudioAttachment() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.audio);
    final path = result?.files.single.path;
    if (path == null || path.isEmpty) return;
    pendingAudioPath.value = path;
    pendingImagePath.value = null;
  }

  void clearPendingAttachment() {
    pendingImagePath.value = null;
    pendingAudioPath.value = null;
  }

  void startReply(ChatMessageModel message) {
    replyingTo.value = message;
  }

  void cancelReply() {
    replyingTo.value = null;
  }

  Future<void> editMessage(String messageId, String text) async {
    final room = currentRoom.value;
    if (room == null) return;
    final index = messages.indexWhere((item) => item.id == messageId);
    if (index == -1) return;
    final previous = messages[index];

    messages[index] = ChatMessageModel(
      id: previous.id,
      userId: previous.userId,
      userName: previous.userName,
      message: text.trim(),
      replyToId: previous.replyToId,
      replyToPreview: previous.replyToPreview,
      imageUrl: previous.imageUrl,
      audioUrl: previous.audioUrl,
      createdAt: previous.createdAt,
      editedAt: DateTime.now(),
      isRead: previous.isRead,
      readCount: previous.readCount,
    );

    if (_config.isDemoMode) {
      await _persistRoomMessages(room.id);
      return;
    }

    try {
      final updated = await _chatRepo.updateMessage(room.id, messageId, {
        'message': text.trim(),
      });
      messages[index] = updated;
      await _persistRoomMessages(room.id);
    } catch (e) {
      messages[index] = previous;
      Get.snackbar(
        'Erreur',
        'Impossible de modifier ce message.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> removeMessage(String messageId) async {
    final room = currentRoom.value;
    if (room == null) return;
    final index = messages.indexWhere((item) => item.id == messageId);
    if (index == -1) return;
    final previous = messages[index];
    messages.removeAt(index);

    if (_config.isDemoMode) {
      await _persistRoomMessages(room.id);
      return;
    }

    try {
      await _chatRepo.deleteMessage(room.id, messageId);
      await _persistRoomMessages(room.id);
    } catch (e) {
      messages.insert(index, previous);
      Get.snackbar(
        'Erreur',
        'Impossible de supprimer ce message.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> markCurrentRoomMessagesRead() async {
    final room = currentRoom.value;
    if (room == null) return;

    if (_config.isDemoMode) {
      messages.assignAll(
        messages
            .map(
              (item) => ChatMessageModel(
                id: item.id,
                userId: item.userId,
                userName: item.userName,
                message: item.message,
                replyToId: item.replyToId,
                replyToPreview: item.replyToPreview,
                imageUrl: item.imageUrl,
                audioUrl: item.audioUrl,
                createdAt: item.createdAt,
                editedAt: item.editedAt,
                isRead: true,
                readCount: item.readCount > 0 ? item.readCount : 1,
              ),
            )
            .toList(),
      );
      await _persistRoomMessages(room.id);
      return;
    }

    try {
      await _chatRepo.markMessagesRead(room.id);
      final refreshedPayload = await _chatRepo.getRoomMessagesPayload(room.id);
      messages.assignAll(
        refreshedPayload.map(ChatMessageModel.fromJson).toList(),
      );
      await _persistRoomMessages(room.id);
    } catch (e) {
      debugPrint('Error marking messages as read: $e');
    }
  }

  Future<void> createCustomRoom({
    required String name,
    required List<String> memberIds,
    String? description,
    String? avatarUrl,
    bool onlyAdminsCanSend = false,
  }) async {
    final churchId = currentChurchId;
    if (churchId == null || churchId.isEmpty) return;

    final userId = currentUserId;
    final uniqueMembers = {
      ...memberIds.where((item) => item.trim().isNotEmpty),
      if (userId != null && userId.isNotEmpty) userId,
    }.toList();

    try {
      isCreatingGroup.value = true;
      if (_config.isDemoMode) {
        final room = ChatRoomModel(
          id: 'room-${DateTime.now().millisecondsSinceEpoch}',
          churchId: churchId,
          churchTitle: _session.currentUser.value?.currentChurch?.title,
          roomType: 'CUSTOM',
          roomTypeDisplay: 'Groupe',
          name: name.trim(),
          description: description?.trim() ?? '',
          avatarUrl: avatarUrl,
          onlyAdminsCanSend: onlyAdminsCanSend,
          membersCount: uniqueMembers.length,
          membersList: churchMembers
              .where((member) => uniqueMembers.contains(member.id))
              .map(
                (member) => ChatMember(
                  id: member.id,
                  name: member.name,
                  phoneNumber: member.phoneNumber,
                  email: member.email,
                  pictureUrl: member.pictureUrl,
                ),
              )
              .toList(),
          createdById: currentUserId,
          createdByName: _session.currentUser.value?.name,
          createdAt: DateTime.now(),
        );
        rooms.insert(0, room);
        return;
      }
      final room = await _chatRepo.createRoom(churchId, {
        'room_type': 'CUSTOM',
        'name': name.trim(),
        'description': description?.trim() ?? '',
        if ((avatarUrl ?? '').trim().isNotEmpty)
          'avatar_url': avatarUrl!.trim(),
        'only_admins_can_send': onlyAdminsCanSend,
        'members': uniqueMembers,
      });
      rooms.insert(0, room);
      Get.snackbar(
        'Groupe créé',
        'Le groupe est prêt pour la discussion.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      debugPrint('Error creating custom room: $e');
      Get.snackbar(
        'Erreur',
        'Impossible de créer le groupe',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isCreatingGroup.value = false;
    }
  }

  Future<void> addMembersToCurrentRoom(List<String> userIds) async {
    final room = currentRoom.value;
    if (room == null || userIds.isEmpty) return;

    if (_config.isDemoMode) {
      await openRoom(room.id);
      return;
    }

    try {
      await _chatRepo.addMembersToRoom(room.id, userIds);
      await openRoom(room.id);
      final churchId = currentChurchId;
      if (churchId != null && churchId.isNotEmpty) {
        await loadRooms(churchId);
      }
      Get.snackbar(
        'Membres ajoutés',
        'Le groupe a été mis à jour.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Impossible d\'ajouter les membres',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> removeMembersFromCurrentRoom(List<String> userIds) async {
    final room = currentRoom.value;
    if (room == null || userIds.isEmpty) return;

    if (_config.isDemoMode) {
      await openRoom(room.id);
      return;
    }

    try {
      await _chatRepo.removeMembersFromRoom(room.id, userIds);
      await openRoom(room.id);
      final churchId = currentChurchId;
      if (churchId != null && churchId.isNotEmpty) {
        await loadRooms(churchId);
      }
      Get.snackbar(
        'Membres retirés',
        'Le groupe a été mis à jour.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Impossible de retirer les membres',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> updateCurrentRoomSettings({
    required String name,
    String? description,
    String? avatarUrl,
    bool? onlyAdminsCanSend,
  }) async {
    final room = currentRoom.value;
    if (room == null) return;

    try {
      isUpdatingGroup.value = true;
      if (_config.isDemoMode) {
        final updated = ChatRoomModel(
          id: room.id,
          churchId: room.churchId,
          churchTitle: room.churchTitle,
          roomType: room.roomType,
          roomTypeDisplay: room.roomTypeDisplay,
          name: name.trim(),
          description: description?.trim() ?? '',
          avatarUrl: avatarUrl,
          onlyAdminsCanSend: onlyAdminsCanSend ?? room.onlyAdminsCanSend,
          commissionId: room.commissionId,
          commissionName: room.commissionName,
          membersCount: room.membersCount,
          membersList: room.membersList,
          createdById: room.createdById,
          createdByName: room.createdByName,
          messages: room.messages,
          lastMessage: room.lastMessage,
          createdAt: room.createdAt,
          updatedAt: DateTime.now(),
        );
        currentRoom.value = updated;
        final index = rooms.indexWhere((item) => item.id == updated.id);
        if (index != -1) {
          rooms[index] = updated;
        }
        return;
      }
      final updated = await _chatRepo.updateRoom(room.id, {
        'name': name.trim(),
        'description': description?.trim() ?? '',
        'avatar_url':
            (avatarUrl ?? '').trim().isEmpty ? null : avatarUrl!.trim(),
        if (onlyAdminsCanSend != null)
          'only_admins_can_send': onlyAdminsCanSend,
      });
      currentRoom.value = updated;
      final index = rooms.indexWhere((item) => item.id == updated.id);
      if (index != -1) {
        rooms[index] = updated;
      }
      Get.snackbar(
        'Groupe mis a jour',
        'Les parametres du groupe ont ete modifies.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Impossible de renommer ce groupe.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isUpdatingGroup.value = false;
    }
  }

  Future<void> leaveCurrentRoom() async {
    final room = currentRoom.value;
    final userId = currentUserId;
    if (room == null || userId == null || userId.isEmpty) return;

    if (_config.isDemoMode) {
      rooms.removeWhere((item) => item.id == room.id);
      currentRoom.value = null;
      messages.clear();
      Get.back();
      return;
    }

    try {
      await _chatRepo.removeMembersFromRoom(room.id, [userId]);
      rooms.removeWhere((item) => item.id == room.id);
      currentRoom.value = null;
      messages.clear();
      _disconnectWebSocket();
      Get.back();
      Get.snackbar(
        'Groupe quitte',
        'Vous avez quitte ce groupe.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Impossible de quitter ce groupe.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> deleteCurrentRoom() async {
    final room = currentRoom.value;
    if (room == null) return;

    if (_config.isDemoMode) {
      rooms.removeWhere((item) => item.id == room.id);
      currentRoom.value = null;
      messages.clear();
      Get.back();
      return;
    }

    try {
      await _chatRepo.deleteRoom(room.id);
      rooms.removeWhere((item) => item.id == room.id);
      currentRoom.value = null;
      messages.clear();
      _disconnectWebSocket();
      Get.back();
      Get.snackbar(
        'Groupe supprime',
        'Le groupe a ete supprime.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Impossible de supprimer ce groupe.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Connect to WebSocket for real-time chat
  Future<void> _connectWebSocket(String roomId) async {
    if (_config.isDemoMode) {
      isConnected.value = true;
      return;
    }
    _disconnectWebSocket();

    try {
      final token = await _storage.getToken();
      if (token == null || token.isEmpty) {
        isConnected.value = false;
        return;
      }
      final wsUrl = '${_config.wsBaseUrl}/ws/chat/$roomId/?token=$token';

      _channel = WebSocketChannel.connect(Uri.parse(wsUrl));
      isConnected.value = true;

      _channel!.stream.listen(
        (data) {
          isConnected.value = true;
          try {
            final json = jsonDecode(data);
            if (json['type'] == 'message') {
              final message = ChatMessageModel.fromJson(json);
              // Avoid duplicates
              if (!messages.any((m) => m.id == message.id)) {
                messages.add(message);
                _persistRoomMessages(roomId);
                _scrollToBottom();
                if (message.userId != currentUserId) {
                  markCurrentRoomMessagesRead();
                }
              }
            }
          } catch (e) {
            debugPrint('WS parse error: $e');
          }
        },
        onError: (error) {
          debugPrint('WS error: $error');
          isConnected.value = false;
        },
        onDone: () {
          debugPrint('WS closed');
          isConnected.value = false;
        },
      );
    } catch (e) {
      debugPrint('WS connection error: $e');
      isConnected.value = false;
    }
  }

  /// Disconnect WebSocket
  void _disconnectWebSocket() {
    _channel?.sink.close();
    _channel = null;
    isConnected.value = false;
  }

  /// Polling Fallback
  void _startPolling(String roomId) {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 4), (timer) async {
      if (isConnected.value) return; // WS is working, ignore polling

      try {
        final recentMessages = await _chatRepo.getRoomMessages(
          roomId,
          limit: 15,
        );
        bool hasNewText = false;

        for (var msg in recentMessages) {
          if (!messages.any((m) => m.id == msg.id)) {
            messages.add(msg);
            hasNewText = true;
          }
        }

        if (hasNewText) {
          messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
          _persistRoomMessages(roomId);
          _scrollToBottom();
        }
      } catch (e) {
        debugPrint('Polling error: $e');
      }
    });
  }

  /// Scroll to bottom of message list
  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (scrollController.hasClients) {
        final positions = scrollController.positions.toList();
        if (positions.isEmpty) return;
        final target = positions
            .map((position) => position.maxScrollExtent)
            .reduce(math.max);
        scrollController.animateTo(
          target,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _persistRoomMessages(String roomId) async {
    await _cache.saveMap(
      AppValues.cacheChatMessages,
      {
        'results': messages
            .map(
              (message) => {
                'id': message.id,
                'user_id': message.userId,
                'user_name': message.userName,
                'message': message.message,
                'image_url': message.imageUrl,
                'audio_url': message.audioUrl,
                'created_at': message.createdAt.toIso8601String(),
              },
            )
            .toList(),
      },
      scope: roomId,
      ttlSeconds: AppValues.shortCacheDuration,
    );
  }

  /// Create a new chat room
  Future<void> createRoom(String churchId, Map<String, dynamic> data) async {
    try {
      isLoading.value = true;
      final room = await _chatRepo.createRoom(churchId, data);
      rooms.add(room);
      await _cache.saveMap(
        AppValues.cacheChatRooms,
        {
          'results': rooms
              .map(
                (roomItem) => {
                  'id': roomItem.id,
                  'church': roomItem.churchId,
                  'church_title': roomItem.churchTitle,
                  'room_type': roomItem.roomType,
                  'room_type_display': roomItem.roomTypeDisplay,
                  'name': roomItem.name,
                  'commission': roomItem.commissionId,
                  'commission_name': roomItem.commissionName,
                  'members_count': roomItem.membersCount,
                  'members_list': roomItem.membersList
                      .map(
                        (member) => {
                          'id': member.id,
                          'name': member.name,
                          'phone_number': member.phoneNumber,
                          'email': member.email,
                          'picture_url': member.pictureUrl,
                        },
                      )
                      .toList(),
                  'created_by': roomItem.createdById,
                  'created_by_name': roomItem.createdByName,
                  'messages': roomItem.messages
                      .map(
                        (message) => {
                          'id': message.id,
                          'user_id': message.userId,
                          'user_name': message.userName,
                          'message': message.message,
                          'image_url': message.imageUrl,
                          'audio_url': message.audioUrl,
                          'created_at': message.createdAt.toIso8601String(),
                        },
                      )
                      .toList(),
                  'last_message': roomItem.lastMessage,
                  'created_at': roomItem.createdAt.toIso8601String(),
                  'updated_at': roomItem.updatedAt?.toIso8601String(),
                },
              )
              .toList(),
        },
        scope: churchId,
        ttlSeconds: AppValues.shortCacheDuration,
      );

      Get.snackbar(
        'Succès',
        'Salle de chat créée',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar('Erreur', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }
}
