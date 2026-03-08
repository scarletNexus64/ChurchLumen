import 'package:get/get.dart';
import '../services/api_service.dart';
import '../api/api_endpoints.dart';
import '../models/testimony_model.dart';
import '../models/programme_model.dart';
import '../models/commission_model.dart';
import '../models/chat_model.dart';
import '../models/subscription_model.dart';

/// Repository pour les témoignages
class TestimonyRepository {
  final ApiService _api = Get.find<ApiService>();

  Future<List<TestimonyModel>> getChurchTestimonies(String churchId, {int page = 1}) async {
    final response = await _api.get(
      ApiEndpoints.churchTestimonies(churchId),
      queryParameters: {'page': page},
    );
    final data = response.data;
    if (data is List) return data.map((e) => TestimonyModel.fromJson(e)).toList();
    if (data is Map && data['results'] != null) {
      return (data['results'] as List).map((e) => TestimonyModel.fromJson(e)).toList();
    }
    return [];
  }

  Future<TestimonyModel> createTestimony(String churchId, Map<String, dynamic> data) async {
    final response = await _api.post(ApiEndpoints.createTestimony(churchId), data: data);
    return TestimonyModel.fromJson(response.data);
  }

  Future<Map<String, dynamic>> toggleLike(String churchId, String testimonyId) async {
    final response = await _api.post(ApiEndpoints.toggleLikeTestimony(churchId, testimonyId));
    return response.data;
  }

  Future<List<TestimonyModel>> getMyTestimonies() async {
    final response = await _api.get(ApiEndpoints.myTestimonies);
    final data = response.data;
    if (data is List) return data.map((e) => TestimonyModel.fromJson(e)).toList();
    if (data is Map && data['results'] != null) {
      return (data['results'] as List).map((e) => TestimonyModel.fromJson(e)).toList();
    }
    return [];
  }
}

/// Repository pour les programmes
class ProgrammeRepository {
  final ApiService _api = Get.find<ApiService>();

  Future<List<ProgrammeModel>> getChurchProgrammes(String churchId, {int page = 1}) async {
    final response = await _api.get(
      ApiEndpoints.churchProgrammes(churchId),
      queryParameters: {'page': page},
    );
    final data = response.data;
    if (data is List) return data.map((e) => ProgrammeModel.fromJson(e)).toList();
    if (data is Map && data['results'] != null) {
      return (data['results'] as List).map((e) => ProgrammeModel.fromJson(e)).toList();
    }
    return [];
  }

  Future<ProgrammeModel> getProgrammeDetail(String churchId, String programmeId) async {
    final response = await _api.get(ApiEndpoints.programmeDetail(churchId, programmeId));
    return ProgrammeModel.fromJson(response.data);
  }

  Future<Map<String, dynamic>> joinProgramme(String churchId, String programmeId) async {
    final response = await _api.post(ApiEndpoints.joinProgramme(churchId, programmeId));
    return response.data;
  }

  Future<void> leaveProgramme(String churchId, String programmeId) async {
    await _api.post(ApiEndpoints.leaveProgramme(churchId, programmeId));
  }

  Future<Map<String, dynamic>> getProgrammeContent(String churchId, String programmeId) async {
    final response = await _api.get(ApiEndpoints.programmeContent(churchId, programmeId));
    return response.data;
  }
}

/// Repository pour les commissions
class CommissionRepository {
  final ApiService _api = Get.find<ApiService>();

  Future<List<CommissionModel>> listCommissions() async {
    final response = await _api.get(ApiEndpoints.listCommissions);
    final data = response.data;
    if (data is List) return data.map((e) => CommissionModel.fromJson(e)).toList();
    if (data is Map && data['results'] != null) {
      return (data['results'] as List).map((e) => CommissionModel.fromJson(e)).toList();
    }
    return [];
  }

  Future<List<ChurchCommissionModel>> getChurchCommissions(String churchId) async {
    final response = await _api.get(ApiEndpoints.churchCommissions(churchId));
    final data = response.data;
    if (data is List) return data.map((e) => ChurchCommissionModel.fromJson(e)).toList();
    if (data is Map && data['results'] != null) {
      return (data['results'] as List).map((e) => ChurchCommissionModel.fromJson(e)).toList();
    }
    return [];
  }

  Future<void> leaveCommission(String churchId, String commissionId) async {
    await _api.post(ApiEndpoints.leaveCommission(churchId, commissionId));
  }
}

/// Repository pour le chat
class ChatRepository {
  final ApiService _api = Get.find<ApiService>();

  Future<List<ChatRoomModel>> getChatRooms(int churchId) async {
    final response = await _api.get(ApiEndpoints.chatRooms(churchId));
    final data = response.data;
    if (data is List) return data.map((e) => ChatRoomModel.fromJson(e)).toList();
    if (data is Map && data['results'] != null) {
      return (data['results'] as List).map((e) => ChatRoomModel.fromJson(e)).toList();
    }
    return [];
  }

  Future<ChatRoomModel> getRoomDetail(int roomId) async {
    final response = await _api.get(ApiEndpoints.roomDetail(roomId));
    return ChatRoomModel.fromJson(response.data);
  }

  Future<List<ChatMessageModel>> getRoomMessages(int roomId, {int page = 1}) async {
    final response = await _api.get(
      ApiEndpoints.roomMessages(roomId),
      queryParameters: {'page': page},
    );
    final data = response.data;
    if (data is List) return data.map((e) => ChatMessageModel.fromJson(e)).toList();
    if (data is Map && data['results'] != null) {
      return (data['results'] as List).map((e) => ChatMessageModel.fromJson(e)).toList();
    }
    return [];
  }

  Future<ChatMessageModel> sendMessage(int roomId, Map<String, dynamic> data) async {
    final response = await _api.post(ApiEndpoints.roomMessages(roomId), data: data);
    return ChatMessageModel.fromJson(response.data);
  }

  Future<ChatRoomModel> createRoom(int churchId, Map<String, dynamic> data) async {
    final response = await _api.post(ApiEndpoints.chatRooms(churchId), data: data);
    return ChatRoomModel.fromJson(response.data);
  }
}

/// Repository pour les abonnements
class SubscriptionRepository {
  final ApiService _api = Get.find<ApiService>();

  Future<List<SubscriptionPlanModel>> getPlans() async {
    final response = await _api.get(ApiEndpoints.subscriptionPlans);
    final data = response.data;
    if (data is List) return data.map((e) => SubscriptionPlanModel.fromJson(e)).toList();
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
}
