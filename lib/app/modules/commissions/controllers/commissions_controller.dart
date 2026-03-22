import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/utils/app_config.dart';
import '../../../data/demo/demo_data.dart';
import '../../../data/models/commission_model.dart';
import '../../../data/repositories/feature_repositories.dart';
import '../../../data/services/session_service.dart';

class CommissionsController extends GetxController {
  final CommissionRepository _repository = CommissionRepository();
  final SessionService _session = Get.find<SessionService>();
  final AppConfig _config = AppConfig();

  final RxList<CommissionModel> commissions = <CommissionModel>[].obs;
  final RxList<ChurchCommissionModel> churchMemberships =
      <ChurchCommissionModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxnString processingCommissionId = RxnString();

  String? get currentChurchId => _session.currentChurchId.value;
  String get currentUserId => _session.currentUser.value?.id ?? '';

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  Future<void> loadData() async {
    if (_config.isDemoMode) {
      commissions.value = DemoData.demoCommissions();
      churchMemberships.value = DemoData.demoChurchMemberships();
      return;
    }

    final churchId = currentChurchId;
    if (churchId == null || churchId.isEmpty) {
      commissions.clear();
      churchMemberships.clear();
      return;
    }

    try {
      isLoading.value = true;
      final results = await Future.wait([
        _repository.listCommissions(),
        _repository.getChurchCommissions(churchId),
      ]);
      commissions.value = results[0] as List<CommissionModel>;
      churchMemberships.value = results[1] as List<ChurchCommissionModel>;
    } catch (e) {
      debugPrint('Error loading commissions: $e');
    } finally {
      isLoading.value = false;
    }
  }

  bool isMember(String commissionId) {
    return churchMemberships.any(
      (item) =>
          item.commission.id == commissionId && item.user.id == currentUserId,
    );
  }

  String membershipRole(String commissionId) {
    final item = churchMemberships.firstWhereOrNull(
      (entry) =>
          entry.commission.id == commissionId && entry.user.id == currentUserId,
    );
    return item?.role ?? 'MEMBER';
  }

  int membersCount(String commissionId) {
    return churchMemberships
        .where((item) => item.commission.id == commissionId)
        .length;
  }

  Future<void> toggleMembership(CommissionModel commission) async {
    if (_config.isDemoMode) {
      processingCommissionId.value = commission.id;
      final existing = churchMemberships.firstWhereOrNull(
        (item) =>
            item.commission.id == commission.id &&
            item.user.id == currentUserId,
      );
      if (existing != null) {
        churchMemberships.remove(existing);
      } else {
        churchMemberships.add(
          ChurchCommissionModel(
            id: 'membership-${DateTime.now().millisecondsSinceEpoch}',
            churchId: currentChurchId,
            commission: CommissionInfo(
              id: commission.id,
              name: commission.name,
              engName: commission.engName,
              logo: commission.logo,
            ),
            user: CommissionMemberInfo(
              id: currentUserId,
              name: _session.currentUser.value?.name ?? 'Demo',
              phoneNumber: _session.currentUser.value?.phoneNumber ?? '',
              pictureUrl: _session.currentUser.value?.pictureUrl,
            ),
            role: 'MEMBER',
          ),
        );
      }
      processingCommissionId.value = null;
      return;
    }

    final churchId = currentChurchId;
    if (churchId == null || churchId.isEmpty) {
      Get.snackbar('Erreur', 'Aucune église active');
      return;
    }

    try {
      processingCommissionId.value = commission.id;
      if (isMember(commission.id)) {
        await _repository.leaveCommission(churchId, commission.id);
      } else {
        await _repository.joinCommission(churchId, commission.id);
      }
      await loadData();
    } catch (e) {
      Get.snackbar('Erreur', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      processingCommissionId.value = null;
    }
  }
}
