import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/church_model.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/church_repository.dart';
import '../../../data/services/storage_service.dart';
import '../../../routes/app_routes.dart';

class ChurchController extends GetxController {
  final ChurchRepository _churchRepo = ChurchRepository();
  final StorageService _storage = Get.find<StorageService>();

  // Observable data
  final Rx<ChurchModel?> currentChurch = Rx<ChurchModel?>(null);
  final RxList<ChurchModel> myChurches = <ChurchModel>[].obs;
  final RxList<UserModel> members = <UserModel>[].obs;
  final RxList<ChurchModel> subChurches = <ChurchModel>[].obs;

  // Loading states
  final RxBool isLoading = false.obs;
  final RxBool isMembersLoading = false.obs;

  // Join church
  final joinCodeController = TextEditingController();
  final RxBool isJoining = false.obs;

  String? get currentChurchId => _storage.getCurrentChurchId();

  @override
  void onInit() {
    super.onInit();
    loadMyChurches();
  }

  @override
  void onClose() {
    joinCodeController.dispose();
    super.onClose();
  }

  /// Load all my churches
  Future<void> loadMyChurches() async {
    try {
      isLoading.value = true;
      myChurches.value = await _churchRepo.getMyChurches();

      // If we have a current church ID, find it
      if (currentChurchId != null && myChurches.isNotEmpty) {
        final found = myChurches.firstWhereOrNull(
          (c) => c.id == currentChurchId,
        );
        if (found != null) {
          currentChurch.value = found;
        }
      }
    } catch (e) {
      debugPrint('Error loading churches: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Join a church by code
  Future<void> joinChurch() async {
    final codeText = joinCodeController.text.trim();
    if (codeText.isEmpty) {
      _showError('Veuillez entrer le code de l\'église');
      return;
    }

    final code = int.tryParse(codeText);
    if (code == null) {
      _showError('Code invalide');
      return;
    }

    try {
      isJoining.value = true;
      final result = await _churchRepo.joinChurch(code);

      Get.snackbar(
        'Succès',
        'Vous avez rejoint l\'église !',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      // Reload churches
      await loadMyChurches();
      joinCodeController.clear();

      // Navigate to home
      Get.offAllNamed(AppRoutes.home);
    } catch (e) {
      _showError(e.toString());
    } finally {
      isJoining.value = false;
    }
  }

  /// Leave a church
  Future<void> leaveChurch(String churchId) async {
    try {
      isLoading.value = true;
      await _churchRepo.leaveChurch(churchId);

      Get.snackbar(
        'Succès',
        'Vous avez quitté l\'église',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      // Clear current church if it was this one
      if (currentChurchId == churchId) {
        await _storage.remove('current_church');
        currentChurch.value = null;
      }

      await loadMyChurches();
    } catch (e) {
      _showError(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  /// Load church members
  Future<void> loadMembers(String churchId) async {
    try {
      isMembersLoading.value = true;
      members.value = await _churchRepo.getChurchMembers(churchId);
    } catch (e) {
      debugPrint('Error loading members: $e');
    } finally {
      isMembersLoading.value = false;
    }
  }

  /// Load sub-churches
  Future<void> loadSubChurches(String churchId) async {
    try {
      subChurches.value = await _churchRepo.getSubChurches(churchId);
    } catch (e) {
      debugPrint('Error loading sub-churches: $e');
    }
  }

  /// Switch current church
  Future<void> switchChurch(ChurchModel church) async {
    currentChurch.value = church;
    await _storage.saveCurrentChurchId(church.id);
    Get.snackbar(
      'Église changée',
      'Vous êtes maintenant dans ${church.title}',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  /// Update church
  Future<void> updateChurch(String churchId, Map<String, dynamic> data) async {
    try {
      isLoading.value = true;
      final updated = await _churchRepo.updateChurch(churchId, data);
      currentChurch.value = updated;

      // Update in list
      final index = myChurches.indexWhere((c) => c.id == churchId);
      if (index != -1) {
        myChurches[index] = updated;
      }

      Get.snackbar(
        'Succès',
        'Église mise à jour',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      _showError(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  void _showError(String message) {
    Get.snackbar(
      'Erreur',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Get.theme.colorScheme.error,
      colorText: Colors.white,
    );
  }
}
