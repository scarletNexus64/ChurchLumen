import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/utils/app_config.dart';
import '../../../data/demo/demo_data.dart';
import '../../../data/models/donation_model.dart';
import '../../../data/repositories/donation_repository.dart';
import '../../../data/services/session_service.dart';

class DonateController extends GetxController {
  final DonationRepository _repository = DonationRepository();
  final SessionService _session = Get.find<SessionService>();
  final AppConfig _config = AppConfig();

  final amountController = TextEditingController();
  final messageController = TextEditingController();

  final RxList<DonationCategoryModel> categories =
      <DonationCategoryModel>[].obs;
  final RxList<DonationModel> donations = <DonationModel>[].obs;
  final RxList<DonationModel> churchDonations = <DonationModel>[].obs;
  final RxMap<String, dynamic> stats = <String, dynamic>{}.obs;
  final RxnString selectedCategoryId = RxnString();
  final RxString selectedGateway = 'CASH'.obs;
  final RxBool isLoading = false.obs;
  final RxBool isSubmitting = false.obs;

  String? get currentChurchId => _session.currentChurchId.value;
  bool get canViewChurchHistory =>
      _session.currentUser.value?.isAdmin == true ||
      _session.currentUser.value?.isSuperAdmin == true;

  double get totalMyDonations => donations.fold<double>(
        0,
        (sum, item) => sum + item.amount,
      );

  double get thisMonthMyDonations {
    final now = DateTime.now();
    return donations
        .where(
          (item) =>
              item.createdAt != null &&
              item.createdAt!.year == now.year &&
              item.createdAt!.month == now.month,
        )
        .fold<double>(0, (sum, item) => sum + item.amount);
  }

  int get completedChurchDonationsCount =>
      churchDonations.where((item) => item.withdrawed).length;

  List<DonationModel> get recentChurchDonations {
    final items = [...churchDonations];
    items.sort((a, b) {
      final left = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final right = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return right.compareTo(left);
    });
    return items.take(8).toList();
  }

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  @override
  void onClose() {
    amountController.dispose();
    messageController.dispose();
    super.onClose();
  }

  Future<void> loadData() async {
    if (_config.isDemoMode) {
      categories.value = DemoData.demoDonationCategories();
      donations.value = [...DemoData.demoDonations()];
      churchDonations.value = [...DemoData.demoDonations()];
      stats.value = DemoData.demoDonationStats();
      return;
    }

    final churchId = currentChurchId;
    if (churchId == null || churchId.isEmpty) {
      donations.clear();
      churchDonations.clear();
      categories.clear();
      stats.clear();
      return;
    }

    try {
      isLoading.value = true;
      final futures = <Future<dynamic>>[
        _repository.getDonationCategories(),
        _repository.getMyDonations(),
        _repository.getDonationStats(churchId),
      ];
      if (canViewChurchHistory) {
        futures.add(_repository.getChurchDonations(churchId));
      }
      final results = await Future.wait(futures);
      categories.value = results[0] as List<DonationCategoryModel>;
      donations.value = [...results[1] as List<DonationModel>]..sort((a, b) {
          final left = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final right = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          return right.compareTo(left);
        });
      stats.value = Map<String, dynamic>.from(results[2] as Map);
      if (canViewChurchHistory && results.length > 3) {
        churchDonations.value = [...results[3] as List<DonationModel>]
          ..sort((a, b) {
            final left = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
            final right = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
            return right.compareTo(left);
          });
      } else {
        churchDonations.clear();
      }
    } catch (e) {
      debugPrint('Error loading donation data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> submitDonation() async {
    if (_config.isDemoMode) {
      final amount = double.tryParse(amountController.text.trim());
      if (amount == null || amount <= 0) {
        Get.snackbar('Erreur', 'Entre un montant valide');
        return;
      }
      final category = categories.firstWhereOrNull(
        (item) => item.id == selectedCategoryId.value,
      );
      final donation = DonationModel(
        id: 'donation-${DateTime.now().millisecondsSinceEpoch}',
        user: DonationUser(
          id: _session.currentUser.value?.id ?? 'demo-user',
          phoneNumber: _session.currentUser.value?.phoneNumber ?? '',
          name: _session.currentUser.value?.name ?? 'Demo',
        ),
        church: DonationChurch(
          id: currentChurchId ?? DemoData.demoChurchMini.id,
          title: _session.currentUser.value?.currentChurch?.title ??
              DemoData.demoChurchMini.title,
          code: DemoData.demoChurchMini.code,
        ),
        category: category == null
            ? null
            : DonationCategoryInfo(id: category.id, name: category.name),
        amount: amount,
        currency: 'XAF',
        gateway: selectedGateway.value,
        message: messageController.text.trim(),
        createdAt: DateTime.now(),
      );
      donations.insert(0, donation);
      churchDonations.insert(0, donation);
      stats.value = {
        ...stats,
        'total_amount': (stats['total_amount'] ?? 0) + amount,
        'total_count': (stats['total_count'] ?? 0) + 1,
      };
      amountController.clear();
      messageController.clear();
      Get.snackbar(
        'Succès',
        'Votre don demo a été enregistré.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final churchId = currentChurchId;
    if (churchId == null || churchId.isEmpty) {
      Get.snackbar('Erreur', 'Aucune église active');
      return;
    }

    final amount = double.tryParse(amountController.text.trim());
    if (amount == null || amount <= 0) {
      Get.snackbar('Erreur', 'Entre un montant valide');
      return;
    }

    try {
      isSubmitting.value = true;
      await _repository.makeDonation(churchId, {
        'amount': amount,
        'gateway': selectedGateway.value,
        'message': messageController.text.trim(),
        if ((selectedCategoryId.value ?? '').isNotEmpty)
          'category': selectedCategoryId.value,
      });

      amountController.clear();
      messageController.clear();
      Get.snackbar(
        'Succès',
        'Votre don a été enregistré.',
        snackPosition: SnackPosition.BOTTOM,
      );
      await loadData();
    } catch (e) {
      Get.snackbar('Erreur', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isSubmitting.value = false;
    }
  }

  void applyQuickAmount(int value) {
    amountController.text = '$value';
  }
}
