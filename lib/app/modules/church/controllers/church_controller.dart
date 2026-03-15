import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/utils/app_config.dart';
import '../../../data/demo/demo_data.dart';
import '../../../data/models/church_model.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/church_repository.dart';
import '../../../data/services/session_service.dart';
import '../../../routes/app_routes.dart';

class ChurchController extends GetxController {
  final AuthRepository _authRepo = AuthRepository();
  final ChurchRepository _churchRepo = ChurchRepository();
  final SessionService _session = Get.find<SessionService>();
  final AppConfig _config = AppConfig();

  // Observable data
  final Rx<ChurchModel?> currentChurch = Rx<ChurchModel?>(null);
  final RxList<ChurchModel> myChurches = <ChurchModel>[].obs;
  final RxList<UserModel> members = <UserModel>[].obs;
  final RxList<ChurchModel> subChurches = <ChurchModel>[].obs;

  // Loading states
  final RxBool isLoading = false.obs;
  final RxBool isMembersLoading = false.obs;
  final RxBool isSubChurchesLoading = false.obs;

  // Join church
  final joinCodeController = TextEditingController();
  final RxBool isJoining = false.obs;
  Worker? _churchWorker;

  String? get currentChurchId => _session.currentChurchId.value;

  @override
  void onInit() {
    super.onInit();
    _churchWorker = ever<String?>(_session.currentChurchId, (_) {
      loadChurchContext();
    });
    loadChurchContext();
    loadMyChurches();
  }

  @override
  void onClose() {
    _churchWorker?.dispose();
    joinCodeController.dispose();
    super.onClose();
  }

  /// Load all my churches
  Future<void> loadMyChurches() async {
    if (_config.isDemoMode) {
      final church = DemoData.demoChurch();
      myChurches.value = [church];
      currentChurch.value = church;
      return;
    }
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

  Future<void> loadChurchContext() async {
    if (_config.isDemoMode) {
      currentChurch.value = DemoData.demoChurch();
      members.value = DemoData.demoMembers();
      subChurches.clear();
      return;
    }

    final churchId = currentChurchId;
    if (churchId == null || churchId.isEmpty) {
      currentChurch.value = null;
      members.clear();
      subChurches.clear();
      return;
    }

    try {
      isLoading.value = true;
      currentChurch.value = await _churchRepo.getChurchDetail(churchId);
      await Future.wait([loadMembers(churchId), loadSubChurches(churchId)]);
    } catch (e) {
      debugPrint('Error loading church context: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Join a church by code
  Future<void> joinChurch() async {
    if (_config.isDemoMode) {
      Get.snackbar(
        'Mode demo',
        'La demo utilise deja une eglise locale preconfiguree.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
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
      await _churchRepo.joinChurch(code);
      final refreshedUser = await _authRepo.getCurrentUser();
      await _session.setCurrentUser(refreshedUser);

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
    if (_config.isDemoMode) {
      Get.snackbar(
        'Mode demo',
        'Le changement d’eglise n’est pas disponible dans la demo autonome.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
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
        await _session.setCurrentChurchId(null);
        currentChurch.value = null;
      }

      final refreshedUser = await _authRepo.getCurrentUser();
      await _session.setCurrentUser(refreshedUser);
      await loadMyChurches();
    } catch (e) {
      _showError(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  /// Load church members
  Future<void> loadMembers(String churchId) async {
    if (_config.isDemoMode) {
      members.value = DemoData.demoMembers();
      return;
    }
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
    if (_config.isDemoMode) {
      subChurches.clear();
      return;
    }
    try {
      isSubChurchesLoading.value = true;
      subChurches.value = await _churchRepo.getSubChurches(churchId);
    } catch (e) {
      debugPrint('Error loading sub-churches: $e');
    } finally {
      isSubChurchesLoading.value = false;
    }
  }

  /// Switch current church
  Future<void> switchChurch(ChurchModel church) async {
    if (_config.isDemoMode) {
      currentChurch.value = church;
      return;
    }
    currentChurch.value = church;
    await _session.setCurrentChurchId(church.id);
    await loadChurchContext();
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
    if (_config.isDemoMode) {
      currentChurch.value =
          (currentChurch.value ?? DemoData.demoChurch()).copyWith(
        title: data['title']?.toString(),
        description: data['description']?.toString(),
        logoUrl: data['logo_url']?.toString(),
        city: data['city']?.toString(),
        country: data['country']?.toString(),
      );
      return;
    }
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
