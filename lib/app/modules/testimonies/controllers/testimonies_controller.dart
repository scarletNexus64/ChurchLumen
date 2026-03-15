import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/utils/app_config.dart';
import '../../../data/demo/demo_data.dart';
import '../../../data/models/testimony_model.dart';
import '../../../data/repositories/feature_repositories.dart';
import '../../../data/services/session_service.dart';

class TestimoniesController extends GetxController {
  final TestimonyRepository _repository = TestimonyRepository();
  final SessionService _session = Get.find<SessionService>();
  final AppConfig _config = AppConfig();

  final titleController = TextEditingController();
  final contentController = TextEditingController();
  final audioUrlController = TextEditingController();

  final RxString selectedType = 'TEXT'.obs;
  final RxList<TestimonyModel> churchTestimonies = <TestimonyModel>[].obs;
  final RxList<TestimonyModel> myTestimonies = <TestimonyModel>[].obs;
  final RxList<TestimonyModel> pendingTestimonies = <TestimonyModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxBool isModerating = false.obs;
  final Rx<TestimonyModel?> editingTestimony = Rx<TestimonyModel?>(null);
  String? _lastHandledRouteTestimonyId;
  String? _pendingRouteTestimonyId;
  Worker? _churchWorker;

  String? get currentChurchId => _session.currentChurchId.value;
  String? get currentUserId => _session.currentUser.value?.id;
  bool get canModerateTestimonies =>
      _session.currentUser.value?.isAdmin == true ||
      _session.currentUser.value?.isSuperAdmin == true;
  bool get isEditing => editingTestimony.value != null;

  @override
  void onInit() {
    super.onInit();
    _churchWorker = ever<String?>(_session.currentChurchId, (_) => loadData());
    loadData();
  }

  @override
  void onClose() {
    _churchWorker?.dispose();
    titleController.dispose();
    contentController.dispose();
    audioUrlController.dispose();
    super.onClose();
  }

  Future<void> loadData() async {
    if (_config.isDemoMode) {
      churchTestimonies.value = DemoData.demoChurchTestimonies();
      myTestimonies.value = DemoData.demoMyTestimonies();
      pendingTestimonies.value =
          myTestimonies.where((item) => item.isPending).toList();
      return;
    }

    final churchId = currentChurchId;
    if (churchId == null || churchId.isEmpty) {
      churchTestimonies.clear();
      myTestimonies.clear();
      pendingTestimonies.clear();
      return;
    }

    try {
      isLoading.value = true;
      final futures = <Future<dynamic>>[
        _repository.getChurchTestimonies(churchId),
        _repository.getMyTestimonies(),
        if (canModerateTestimonies)
          _repository.getPendingTestimonies(churchId)
        else
          Future.value(<TestimonyModel>[]),
      ];
      final results = await Future.wait(futures);
      churchTestimonies.value = results[0];
      myTestimonies.value = results[1];
      pendingTestimonies.value = (results[2] as List).cast<TestimonyModel>();
    } catch (e) {
      debugPrint('Error loading testimonies: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void capturePendingRouteTestimonyId() {
    final args = Get.arguments;
    if (args is! Map) return;
    final testimonyId = args['testimonyId']?.toString().trim() ?? '';
    if (testimonyId.isEmpty || testimonyId == _lastHandledRouteTestimonyId) {
      return;
    }
    _pendingRouteTestimonyId = testimonyId;
  }

  String? get pendingRouteTestimonyId => _pendingRouteTestimonyId;

  void markPendingRouteTestimonyHandled() {
    if (_pendingRouteTestimonyId == null) return;
    _lastHandledRouteTestimonyId = _pendingRouteTestimonyId;
    _pendingRouteTestimonyId = null;
  }

  TestimonyModel? findTestimonyById(String testimonyId) {
    for (final item in myTestimonies) {
      if (item.id == testimonyId) return item;
    }
    for (final item in churchTestimonies) {
      if (item.id == testimonyId) return item;
    }
    for (final item in pendingTestimonies) {
      if (item.id == testimonyId) return item;
    }
    return null;
  }

  Future<TestimonyModel?> loadTestimonyDetail(
    String testimonyId, {
    bool recordView = true,
  }) async {
    if (_config.isDemoMode) {
      return findTestimonyById(testimonyId);
    }

    final churchId = currentChurchId;
    if (churchId == null || churchId.isEmpty) {
      return findTestimonyById(testimonyId);
    }

    try {
      var detailed =
          await _repository.getTestimonyDetail(churchId, testimonyId);
      if (recordView && detailed.isApproved && detailed.isPublic) {
        final result = await _repository.incrementTestimonyView(
          churchId,
          testimonyId,
        );
        final serverViews = result['views_count'];
        final resolvedViews = serverViews is int
            ? serverViews
            : int.tryParse(serverViews?.toString() ?? '');
        detailed = TestimonyModel(
          id: detailed.id,
          churchId: detailed.churchId,
          churchTitle: detailed.churchTitle,
          userId: detailed.userId,
          userName: detailed.userName,
          userPicture: detailed.userPicture,
          type: detailed.type,
          title: detailed.title,
          textContent: detailed.textContent,
          audioUrl: detailed.audioUrl,
          duration: detailed.duration,
          status: detailed.status,
          isPublic: detailed.isPublic,
          viewsCount: resolvedViews ?? detailed.viewsCount,
          likesCount: detailed.likesCount,
          userLiked: detailed.userLiked,
          createdAt: detailed.createdAt,
          updatedAt: detailed.updatedAt,
          approvedAt: detailed.approvedAt,
          approvedBy: detailed.approvedBy,
          approvedByName: detailed.approvedByName,
          rejectionReason: detailed.rejectionReason,
        );
      }
      _replaceTestimony(detailed);
      return detailed;
    } catch (e) {
      debugPrint('Error loading testimony detail: $e');
      return findTestimonyById(testimonyId);
    }
  }

  void startEditing(TestimonyModel testimony) {
    editingTestimony.value = testimony;
    selectedType.value = testimony.type;
    titleController.text = testimony.title;
    contentController.text = testimony.textContent ?? '';
    audioUrlController.text = testimony.audioUrl ?? '';
  }

  void cancelEditing() {
    editingTestimony.value = null;
    titleController.clear();
    contentController.clear();
    audioUrlController.clear();
    selectedType.value = 'TEXT';
  }

  Future<void> toggleLike(TestimonyModel testimony) async {
    if (_config.isDemoMode) {
      final isCurrentlyLiked = testimony.userLiked;
      _replaceTestimony(
        testimony.copyWith(
          userLiked: !isCurrentlyLiked,
          likesCount: isCurrentlyLiked
              ? (testimony.likesCount > 0 ? testimony.likesCount - 1 : 0)
              : testimony.likesCount + 1,
        ),
      );
      return;
    }

    final churchId = currentChurchId;
    if (churchId == null || churchId.isEmpty || !testimony.isApproved) {
      return;
    }

    final isCurrentlyLiked = testimony.userLiked;
    final updated = testimony.copyWith(
      userLiked: !isCurrentlyLiked,
      likesCount: isCurrentlyLiked
          ? (testimony.likesCount > 0 ? testimony.likesCount - 1 : 0)
          : testimony.likesCount + 1,
    );
    _replaceTestimony(updated);

    try {
      final result = await _repository.toggleLike(churchId, testimony.id);
      final serverLiked = result['liked'] == true;
      final serverLikesCount = result['likes_count'];
      final resolvedLikesCount = serverLikesCount is int
          ? serverLikesCount
          : int.tryParse(serverLikesCount?.toString() ?? '');
      _replaceTestimony(
        testimony.copyWith(
          userLiked: serverLiked,
          likesCount: resolvedLikesCount ?? updated.likesCount,
        ),
      );
    } catch (e) {
      _replaceTestimony(testimony);
      Get.snackbar(
        'Erreur',
        'Impossible de liker ce temoignage.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void _replaceTestimony(TestimonyModel testimony) {
    final myIndex = myTestimonies.indexWhere((item) => item.id == testimony.id);
    if (myIndex != -1) {
      myTestimonies[myIndex] = testimony;
    }

    final churchIndex = churchTestimonies.indexWhere(
      (item) => item.id == testimony.id,
    );
    if (churchIndex != -1) {
      churchTestimonies[churchIndex] = testimony;
    }

    final pendingIndex = pendingTestimonies.indexWhere(
      (item) => item.id == testimony.id,
    );
    if (pendingIndex != -1) {
      pendingTestimonies[pendingIndex] = testimony;
    }
  }

  Future<void> approvePendingTestimony(TestimonyModel testimony) async {
    if (_config.isDemoMode) {
      pendingTestimonies.removeWhere((item) => item.id == testimony.id);
      final approved = TestimonyModel(
        id: testimony.id,
        churchId: testimony.churchId,
        churchTitle: testimony.churchTitle,
        userId: testimony.userId,
        userName: testimony.userName,
        userPicture: testimony.userPicture,
        type: testimony.type,
        title: testimony.title,
        textContent: testimony.textContent,
        audioUrl: testimony.audioUrl,
        duration: testimony.duration,
        status: 'APPROVED',
        isPublic: true,
        viewsCount: testimony.viewsCount,
        likesCount: testimony.likesCount,
        userLiked: testimony.userLiked,
        createdAt: testimony.createdAt,
        approvedAt: DateTime.now(),
      );
      _replaceTestimony(approved);
      if (!churchTestimonies.any((item) => item.id == approved.id)) {
        churchTestimonies.insert(0, approved);
      }
      return;
    }

    final churchId = currentChurchId;
    if (churchId == null || churchId.isEmpty) return;

    try {
      isModerating.value = true;
      final approved =
          await _repository.approveTestimony(churchId, testimony.id);
      pendingTestimonies.removeWhere((item) => item.id == testimony.id);
      _replaceTestimony(approved);
      if (approved.isPublic &&
          !churchTestimonies.any((item) => item.id == approved.id)) {
        churchTestimonies.insert(0, approved);
      }
      Get.snackbar(
        'Temoignage approuve',
        'Le temoignage est maintenant visible.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Impossible d\'approuver ce temoignage.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isModerating.value = false;
    }
  }

  Future<void> rejectPendingTestimony(
    TestimonyModel testimony,
    String reason,
  ) async {
    if (_config.isDemoMode) {
      pendingTestimonies.removeWhere((item) => item.id == testimony.id);
      _replaceTestimony(
        TestimonyModel(
          id: testimony.id,
          churchId: testimony.churchId,
          churchTitle: testimony.churchTitle,
          userId: testimony.userId,
          userName: testimony.userName,
          userPicture: testimony.userPicture,
          type: testimony.type,
          title: testimony.title,
          textContent: testimony.textContent,
          audioUrl: testimony.audioUrl,
          duration: testimony.duration,
          status: 'REJECTED',
          isPublic: false,
          viewsCount: testimony.viewsCount,
          likesCount: testimony.likesCount,
          userLiked: testimony.userLiked,
          createdAt: testimony.createdAt,
          rejectionReason: reason.trim(),
        ),
      );
      return;
    }

    final churchId = currentChurchId;
    if (churchId == null || churchId.isEmpty) return;

    try {
      isModerating.value = true;
      final rejected = await _repository.rejectTestimony(
        churchId,
        testimony.id,
        reason.trim(),
      );
      pendingTestimonies.removeWhere((item) => item.id == testimony.id);
      _replaceTestimony(rejected);
      Get.snackbar(
        'Temoignage refuse',
        'Le temoignage a ete refuse.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Impossible de refuser ce temoignage.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isModerating.value = false;
    }
  }

  Future<void> submit() async {
    if (_config.isDemoMode) {
      if (titleController.text.trim().isEmpty) {
        Get.snackbar('Erreur', 'Le titre est requis');
        return;
      }
      final editing = editingTestimony.value;
      final draft = TestimonyModel(
        id: editing?.id ?? 'testimony-${DateTime.now().millisecondsSinceEpoch}',
        churchId: currentChurchId ?? DemoData.demoChurchMini.id,
        churchTitle: _session.currentUser.value?.currentChurch?.title ??
            DemoData.demoChurchMini.title,
        userId: currentUserId,
        userName: _session.currentUser.value?.name,
        userPicture: _session.currentUser.value?.pictureUrl,
        type: selectedType.value,
        title: titleController.text.trim(),
        textContent:
            selectedType.value == 'TEXT' ? contentController.text.trim() : null,
        audioUrl: selectedType.value == 'AUDIO'
            ? audioUrlController.text.trim()
            : null,
        duration: selectedType.value == 'AUDIO' ? 60 : null,
        status: editing == null ? 'PENDING' : editing.status,
        isPublic: editing?.isPublic ?? false,
        viewsCount: editing?.viewsCount ?? 0,
        likesCount: editing?.likesCount ?? 0,
        userLiked: editing?.userLiked ?? false,
        createdAt: editing?.createdAt ?? DateTime.now(),
      );
      if (editing == null) {
        myTestimonies.insert(0, draft);
        pendingTestimonies.insert(0, draft);
      } else {
        _replaceTestimony(draft);
      }
      cancelEditing();
      Get.snackbar(
        'Succès',
        editing == null
            ? 'Votre témoignage demo a été soumis.'
            : 'Votre témoignage demo a ete modifie.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final churchId = currentChurchId;
    if (churchId == null || churchId.isEmpty) {
      Get.snackbar('Erreur', 'Aucune église active');
      return;
    }

    if (titleController.text.trim().isEmpty) {
      Get.snackbar('Erreur', 'Le titre est requis');
      return;
    }
    if (selectedType.value == 'TEXT' && contentController.text.trim().isEmpty) {
      Get.snackbar('Erreur', 'Le contenu texte est requis');
      return;
    }
    if (selectedType.value == 'AUDIO' &&
        audioUrlController.text.trim().isEmpty) {
      Get.snackbar('Erreur', 'L’URL audio est requise');
      return;
    }

    try {
      isSubmitting.value = true;
      final payload = {
        'type': selectedType.value,
        'title': titleController.text.trim(),
        'text_content':
            selectedType.value == 'TEXT' ? contentController.text.trim() : null,
        'audio_url': selectedType.value == 'AUDIO'
            ? audioUrlController.text.trim()
            : null,
        'is_public': true,
      };
      final editing = editingTestimony.value;
      if (editing == null) {
        await _repository.createTestimony(churchId, payload);
      } else {
        final updated = await _repository.updateTestimony(
          churchId,
          editing.id,
          payload,
        );
        _replaceTestimony(updated);
      }
      cancelEditing();
      Get.snackbar(
        'Succès',
        editing == null
            ? 'Votre témoignage a été soumis.'
            : 'Votre témoignage a ete modifie.',
        snackPosition: SnackPosition.BOTTOM,
      );
      await loadData();
    } catch (e) {
      Get.snackbar('Erreur', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> deleteOwnTestimony(TestimonyModel testimony) async {
    if (_config.isDemoMode) {
      myTestimonies.removeWhere((item) => item.id == testimony.id);
      churchTestimonies.removeWhere((item) => item.id == testimony.id);
      pendingTestimonies.removeWhere((item) => item.id == testimony.id);
      if (editingTestimony.value?.id == testimony.id) {
        cancelEditing();
      }
      return;
    }

    final churchId = currentChurchId;
    if (churchId == null || churchId.isEmpty) return;

    try {
      await _repository.deleteTestimony(churchId, testimony.id);
      myTestimonies.removeWhere((item) => item.id == testimony.id);
      churchTestimonies.removeWhere((item) => item.id == testimony.id);
      pendingTestimonies.removeWhere((item) => item.id == testimony.id);
      if (editingTestimony.value?.id == testimony.id) {
        cancelEditing();
      }
      Get.snackbar(
        'Temoignage supprime',
        'Le temoignage a ete supprime.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Impossible de supprimer ce temoignage.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
