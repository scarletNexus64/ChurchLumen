import 'package:get/get.dart';
import 'package:dio/dio.dart' as dio;
import '../services/api_service.dart';
import '../api/api_endpoints.dart';
import '../models/testimony_model.dart';
import '../models/programme_model.dart';
import '../models/commission_model.dart';
import '../models/chat_model.dart';
import '../models/notification_model.dart';
import '../models/subscription_model.dart';

/// Repository pour les témoignages
class TestimonyRepository {
  final ApiService _api = Get.find<ApiService>();

  Future<List<TestimonyModel>> getChurchTestimonies(
    String churchId, {
    int page = 1,
  }) async {
    final response = await _api.get(
      ApiEndpoints.churchTestimonies(churchId),
      queryParameters: {'page': page},
    );
    final data = response.data;
    if (data is List) {
      return data.map((e) => TestimonyModel.fromJson(e)).toList();
    }
    if (data is Map && data['results'] != null) {
      return (data['results'] as List)
          .map((e) => TestimonyModel.fromJson(e))
          .toList();
    }
    return [];
  }

  Future<TestimonyModel> createTestimony(
    String churchId,
    Map<String, dynamic> data,
  ) async {
    final response = await _api.post(
      ApiEndpoints.createTestimony(churchId),
      data: data,
    );
    return TestimonyModel.fromJson(response.data);
  }

  Future<TestimonyModel> updateTestimony(
    String churchId,
    String testimonyId,
    Map<String, dynamic> data,
  ) async {
    final response = await _api.patch(
      ApiEndpoints.updateTestimony(churchId, testimonyId),
      data: data,
    );
    return TestimonyModel.fromJson(response.data);
  }

  Future<void> deleteTestimony(String churchId, String testimonyId) async {
    await _api.delete(ApiEndpoints.deleteTestimony(churchId, testimonyId));
  }

  Future<TestimonyModel> getTestimonyDetail(
    String churchId,
    String testimonyId,
  ) async {
    final response = await _api.get(
      ApiEndpoints.testimonyDetail(churchId, testimonyId),
    );
    return TestimonyModel.fromJson(response.data);
  }

  Future<Map<String, dynamic>> incrementTestimonyView(
    String churchId,
    String testimonyId,
  ) async {
    final response = await _api.post(
      ApiEndpoints.incrementTestimonyView(churchId, testimonyId),
    );
    return response.data is Map<String, dynamic>
        ? response.data as Map<String, dynamic>
        : <String, dynamic>{};
  }

  Future<List<TestimonyModel>> getPendingTestimonies(String churchId) async {
    final response = await _api.get(ApiEndpoints.pendingTestimonies(churchId));
    final data = response.data;
    if (data is List) {
      return data.map((e) => TestimonyModel.fromJson(e)).toList();
    }
    if (data is Map && data['results'] != null) {
      return (data['results'] as List)
          .map((e) => TestimonyModel.fromJson(e))
          .toList();
    }
    return [];
  }

  Future<Map<String, dynamic>> toggleLike(
    String churchId,
    String testimonyId,
  ) async {
    final response = await _api.post(
      ApiEndpoints.toggleLikeTestimony(churchId, testimonyId),
    );
    return response.data;
  }

  Future<TestimonyModel> approveTestimony(
    String churchId,
    String testimonyId,
  ) async {
    final response = await _api.post(
      ApiEndpoints.approveTestimony(churchId, testimonyId),
    );
    return TestimonyModel.fromJson(response.data);
  }

  Future<TestimonyModel> rejectTestimony(
    String churchId,
    String testimonyId,
    String reason,
  ) async {
    final response = await _api.post(
      ApiEndpoints.rejectTestimony(churchId, testimonyId),
      data: {'rejection_reason': reason},
    );
    return TestimonyModel.fromJson(response.data);
  }

  Future<List<TestimonyModel>> getMyTestimonies() async {
    final response = await _api.get(ApiEndpoints.myTestimonies);
    final data = response.data;
    if (data is List) {
      return data.map((e) => TestimonyModel.fromJson(e)).toList();
    }
    if (data is Map && data['results'] != null) {
      return (data['results'] as List)
          .map((e) => TestimonyModel.fromJson(e))
          .toList();
    }
    return [];
  }
}

/// Repository pour les programmes
class ProgrammeRepository {
  final ApiService _api = Get.find<ApiService>();

  Future<List<ProgrammeModel>> getChurchProgrammes(
    String churchId, {
    int page = 1,
  }) async {
    final response = await _api.get(
      ApiEndpoints.churchProgrammes(churchId),
      queryParameters: {'page': page},
    );
    final data = response.data;
    if (data is List) {
      return data.map((e) => ProgrammeModel.fromJson(e)).toList();
    }
    if (data is Map && data['results'] != null) {
      return (data['results'] as List)
          .map((e) => ProgrammeModel.fromJson(e))
          .toList();
    }
    return [];
  }

  Future<ProgrammeModel> getProgrammeDetail(
    String churchId,
    String programmeId,
  ) async {
    final response = await _api.get(
      ApiEndpoints.programmeDetail(churchId, programmeId),
    );
    return ProgrammeModel.fromJson(response.data);
  }

  Future<Map<String, dynamic>> joinProgramme(
    String churchId,
    String programmeId,
  ) async {
    final response = await _api.post(
      ApiEndpoints.joinProgramme(churchId, programmeId),
    );
    return response.data;
  }

  Future<void> leaveProgramme(String churchId, String programmeId) async {
    await _api.post(ApiEndpoints.leaveProgramme(churchId, programmeId));
  }

  Future<Map<String, dynamic>> getProgrammeContent(
    String churchId,
    String programmeId,
  ) async {
    final response = await _api.get(
      ApiEndpoints.programmeContent(churchId, programmeId),
    );
    return response.data;
  }
}

/// Repository pour les commissions
class CommissionRepository {
  final ApiService _api = Get.find<ApiService>();

  Future<List<CommissionModel>> listCommissions() async {
    final response = await _api.get(ApiEndpoints.listCommissions);
    final data = response.data;
    if (data is List) {
      return data.map((e) => CommissionModel.fromJson(e)).toList();
    }
    if (data is Map && data['results'] != null) {
      return (data['results'] as List)
          .map((e) => CommissionModel.fromJson(e))
          .toList();
    }
    return [];
  }

  Future<List<ChurchCommissionModel>> getChurchCommissions(
    String churchId,
  ) async {
    final response = await _api.get(ApiEndpoints.churchCommissions(churchId));
    final data = response.data;
    if (data is List) {
      return data.map((e) => ChurchCommissionModel.fromJson(e)).toList();
    }
    if (data is Map && data['results'] != null) {
      return (data['results'] as List)
          .map((e) => ChurchCommissionModel.fromJson(e))
          .toList();
    }
    return [];
  }

  Future<ChurchCommissionModel> joinCommission(
    String churchId,
    String commissionId,
  ) async {
    final response = await _api.post(
      ApiEndpoints.joinCommission(churchId, commissionId),
    );
    return ChurchCommissionModel.fromJson(response.data);
  }

  Future<void> leaveCommission(String churchId, String commissionId) async {
    await _api.post(ApiEndpoints.leaveCommission(churchId, commissionId));
  }
}

/// Repository pour le chat
class ChatRepository {
  final ApiService _api = Get.find<ApiService>();

  List<Map<String, dynamic>> _extractMaps(dynamic data) {
    if (data is List) {
      return data.whereType<Map<String, dynamic>>().toList();
    }
    if (data is Map && data['results'] is List) {
      return (data['results'] as List)
          .whereType<Map<String, dynamic>>()
          .toList();
    }
    return const <Map<String, dynamic>>[];
  }

  Future<List<Map<String, dynamic>>> getChatRoomsPayload(
    String churchId,
  ) async {
    final response = await _api.get(ApiEndpoints.chatRooms(churchId));
    return _extractMaps(response.data);
  }

  Future<List<ChatRoomModel>> getChatRooms(String churchId) async {
    final payload = await getChatRoomsPayload(churchId);
    return payload.map(ChatRoomModel.fromJson).toList();
  }

  Future<ChatRoomModel> getRoomDetail(String roomId) async {
    final response = await _api.get(ApiEndpoints.roomDetail(roomId));
    return ChatRoomModel.fromJson(response.data);
  }

  Future<ChatRoomModel> updateRoom(
    String roomId,
    Map<String, dynamic> data,
  ) async {
    final response =
        await _api.put(ApiEndpoints.roomDetail(roomId), data: data);
    return ChatRoomModel.fromJson(response.data);
  }

  Future<void> deleteRoom(String roomId) async {
    await _api.delete(ApiEndpoints.roomDetail(roomId));
  }

  Future<List<ChatMessageModel>> getRoomMessages(
    String roomId, {
    int limit = 50,
  }) async {
    final payload = await getRoomMessagesPayload(roomId, limit: limit);
    return payload.map(ChatMessageModel.fromJson).toList();
  }

  Future<List<Map<String, dynamic>>> getRoomMessagesPayload(
    String roomId, {
    int limit = 50,
  }) async {
    final response = await _api.get(
      ApiEndpoints.roomMessages(roomId),
      queryParameters: {'limit': limit},
    );
    return _extractMaps(response.data);
  }

  Future<ChatMessageModel> sendMessage(
    String roomId,
    Map<String, dynamic> data,
  ) async {
    final response = await _api.post(
      ApiEndpoints.roomMessages(roomId),
      data: data,
    );
    return ChatMessageModel.fromJson(response.data);
  }

  Future<ChatMessageModel> sendMediaMessage(
    String roomId, {
    String? message,
    String? filePath,
    String? replyToId,
  }) async {
    final formData = dio.FormData.fromMap({
      if ((message ?? '').trim().isNotEmpty) 'message': message!.trim(),
      if ((replyToId ?? '').trim().isNotEmpty) 'reply_to': replyToId,
      if ((filePath ?? '').trim().isNotEmpty)
        'file': await dio.MultipartFile.fromFile(filePath!),
    });
    final response = await _api.post(
      ApiEndpoints.roomMessages(roomId),
      data: formData,
      options: dio.Options(contentType: 'multipart/form-data'),
    );
    return ChatMessageModel.fromJson(response.data);
  }

  Future<ChatMessageModel> updateMessage(
    String roomId,
    String messageId,
    Map<String, dynamic> data,
  ) async {
    final response = await _api.put(
      ApiEndpoints.messageDetail(roomId, messageId),
      data: data,
    );
    return ChatMessageModel.fromJson(response.data);
  }

  Future<void> deleteMessage(String roomId, String messageId) async {
    await _api.delete(ApiEndpoints.messageDetail(roomId, messageId));
  }

  Future<Map<String, dynamic>> markMessagesRead(String roomId) async {
    final response = await _api.post(ApiEndpoints.markRoomMessagesRead(roomId));
    final data = response.data;
    if (data is Map<String, dynamic>) return data;
    return {'marked': 0};
  }

  Future<ChatRoomModel> createRoom(
    String churchId,
    Map<String, dynamic> data,
  ) async {
    final response = await _api.post(
      ApiEndpoints.chatRooms(churchId),
      data: data,
    );
    return ChatRoomModel.fromJson(response.data);
  }

  Future<void> addMembersToRoom(
    String roomId,
    List<String> userIds,
  ) async {
    await _api.post(
      ApiEndpoints.addMemberToRoom(roomId),
      data: {'user_ids': userIds},
    );
  }

  Future<void> removeMembersFromRoom(
    String roomId,
    List<String> userIds,
  ) async {
    await _api.post(
      ApiEndpoints.removeMemberFromRoom(roomId),
      data: {'user_ids': userIds},
    );
  }
}

/// Repository pour les abonnements
class SubscriptionRepository {
  final ApiService _api = Get.find<ApiService>();

  Future<List<SubscriptionPlanModel>> getPlans() async {
    final response = await _api.get(ApiEndpoints.subscriptionPlans);
    final data = response.data;
    if (data is List) {
      return data.map((e) => SubscriptionPlanModel.fromJson(e)).toList();
    }
    return [];
  }

  Future<SubscriptionModel> getChurchSubscription(String churchId) async {
    final response = await _api.get(ApiEndpoints.churchSubscription(churchId));
    return SubscriptionModel.fromJson(response.data);
  }

  Future<Map<String, dynamic>> checkSubscriptionStatus(String churchId) async {
    final response = await _api.get(ApiEndpoints.subscriptionStatus(churchId));
    return response.data;
  }

  Future<Map<String, dynamic>> selectPlan(String churchId, String plan) async {
    final response = await _api.post(
      ApiEndpoints.changeSubscriptionPlan(churchId),
      data: {'plan': plan},
    );
    return response.data;
  }
}

class NotificationRepository {
  final ApiService _api = Get.find<ApiService>();

  Future<Map<String, dynamic>> getNotifications({
    int limit = 20,
    int offset = 0,
  }) async {
    final response = await _api.get(
      ApiEndpoints.notifications,
      queryParameters: {'limit': limit, 'offset': offset},
    );
    final data = response.data;
    if (data is Map<String, dynamic>) return data;
    return {'results': <dynamic>[]};
  }

  Future<NotificationModel> markAsRead(String notificationId) async {
    final response = await _api.post(
      ApiEndpoints.markNotificationRead(notificationId),
    );
    return NotificationModel.fromJson(response.data);
  }

  Future<void> markAllAsRead() async {
    await _api.post(ApiEndpoints.markAllNotificationsRead);
  }
}
