import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../../../core/utils/app_config.dart';
import '../../../data/models/chat_model.dart';
import '../../../data/repositories/feature_repositories.dart';
import '../../../data/services/storage_service.dart';

class ChatController extends GetxController {
  final ChatRepository _chatRepo = ChatRepository();
  final StorageService _storage = Get.find<StorageService>();
  final AppConfig _config = AppConfig();

  // Data
  final RxList<ChatRoomModel> rooms = <ChatRoomModel>[].obs;
  final Rx<ChatRoomModel?> currentRoom = Rx<ChatRoomModel?>(null);
  final RxList<ChatMessageModel> messages = <ChatMessageModel>[].obs;

  // WebSocket
  WebSocketChannel? _channel;
  final RxBool isConnected = false.obs;

  // Loading
  final RxBool isLoading = false.obs;
  final RxBool isSending = false.obs;

  // Input
  final messageController = TextEditingController();
  final scrollController = ScrollController();

  @override
  void onClose() {
    messageController.dispose();
    scrollController.dispose();
    _disconnectWebSocket();
    super.onClose();
  }

  /// Load chat rooms for a church
  Future<void> loadRooms(int churchId) async {
    try {
      isLoading.value = true;
      rooms.value = await _chatRepo.getChatRooms(churchId);
    } catch (e) {
      debugPrint('Error loading rooms: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Open a chat room
  Future<void> openRoom(int roomId) async {
    try {
      isLoading.value = true;

      // Load room details  
      currentRoom.value = await _chatRepo.getRoomDetail(roomId);

      // Load messages
      final roomMessages = await _chatRepo.getRoomMessages(roomId);
      messages.value = roomMessages;

      // Connect WebSocket for real-time updates
      await _connectWebSocket(roomId);

      // Scroll to bottom
      _scrollToBottom();
    } catch (e) {
      debugPrint('Error opening room: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Send a message
  Future<void> sendMessage() async {
    final text = messageController.text.trim();
    if (text.isEmpty || currentRoom.value == null) return;

    try {
      isSending.value = true;

      // Send via API (will also be broadcast via WebSocket)
      final newMessage = await _chatRepo.sendMessage(
        currentRoom.value!.id,
        {'message': text},
      );

      messages.add(newMessage);
      messageController.clear();
      _scrollToBottom();
    } catch (e) {
      debugPrint('Error sending message: $e');
      Get.snackbar('Erreur', 'Impossible d\'envoyer le message',
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isSending.value = false;
    }
  }

  /// Connect to WebSocket for real-time chat
  Future<void> _connectWebSocket(int roomId) async {
    _disconnectWebSocket();

    try {
      final token = await _storage.getToken();
      final wsUrl = '${_config.wsBaseUrl}/ws/chat/$roomId/?token=$token';

      _channel = WebSocketChannel.connect(Uri.parse(wsUrl));
      isConnected.value = true;

      _channel!.stream.listen(
        (data) {
          try {
            final json = jsonDecode(data);
            if (json['type'] == 'chat_message') {
              final message = ChatMessageModel.fromJson(json['message']);
              // Avoid duplicates
              if (!messages.any((m) => m.id == message.id)) {
                messages.add(message);
                _scrollToBottom();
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

  /// Scroll to bottom of message list
  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  /// Create a new chat room
  Future<void> createRoom(int churchId, Map<String, dynamic> data) async {
    try {
      isLoading.value = true;
      final room = await _chatRepo.createRoom(churchId, data);
      rooms.add(room);

      Get.snackbar('Succès', 'Salle de chat créée',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Erreur', e.toString(),
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }
}
