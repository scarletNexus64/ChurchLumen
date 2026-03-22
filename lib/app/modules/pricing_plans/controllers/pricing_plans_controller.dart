import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/subscription_model.dart';
import '../../../data/repositories/feature_repositories.dart';
import '../../../data/services/session_service.dart';
import '../../../routes/app_routes.dart';

class PricingPlansController extends GetxController {
  final SubscriptionRepository _subscriptionRepo = SubscriptionRepository();
  final SessionService _session = Get.find<SessionService>();

  // Plans from API
  final RxList<SubscriptionPlanModel> plans = <SubscriptionPlanModel>[].obs;
  final Rx<SubscriptionPlanModel?> selectedPlan = Rx<SubscriptionPlanModel?>(
    null,
  );
  final PageController pageController = PageController(viewportFraction: 0.9);
  final RxInt currentPage = 0.obs;
  final RxBool isLoading = false.obs;

  // Colors for plans display
  final List<Color> planColors = [
    const Color(0xFF6366F1),
    const Color(0xFF8B5CF6),
    const Color(0xFFEC4899),
    const Color(0xFFF59E0B),
  ];

  @override
  void onInit() {
    super.onInit();
    loadPlans();

    // Listen to page changes
    pageController.addListener(() {
      final page = pageController.page?.round() ?? 0;
      if (page != currentPage.value && page < plans.length) {
        currentPage.value = page;
        selectedPlan.value = plans[page];
      }
    });
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }

  /// Load subscription plans from API
  Future<void> loadPlans() async {
    try {
      isLoading.value = true;
      plans.value = await _subscriptionRepo.getPlans();

      // Pre-select the most popular (or middle) plan
      if (plans.isNotEmpty) {
        final midIndex = (plans.length / 2).floor();
        selectedPlan.value = plans[midIndex];
        currentPage.value = midIndex;

        Future.delayed(const Duration(milliseconds: 100), () {
          if (pageController.hasClients) {
            pageController.jumpToPage(midIndex);
          }
        });
      }
    } catch (e) {
      debugPrint('Error loading plans: $e');
      // If API fails, show message
      Get.snackbar(
        'Info',
        'Plans de tarification non disponibles pour le moment',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Select a plan
  void selectPlan(SubscriptionPlanModel plan) {
    selectedPlan.value = plan;
  }

  /// Get color for plan index
  Color getPlanColor(int index) {
    return planColors[index % planColors.length];
  }

  /// Skip pricing
  void skipPricing() {
    Get.offAllNamed(AppRoutes.home);
  }

  /// Continue with selected plan
  Future<void> continueWithPlan() async {
    if (selectedPlan.value == null) {
      Get.snackbar(
        'Plan requis',
        'Veuillez sélectionner un forfait ou passer cette étape',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.withValues(alpha: 0.9),
        colorText: Colors.white,
      );
      return;
    }

    final churchId = _session.currentChurchId.value;
    if (churchId == null || churchId.isEmpty) {
      Get.offAllNamed(AppRoutes.home);
      return;
    }

    try {
      isLoading.value = true;
      await _subscriptionRepo.selectPlan(
        churchId,
        selectedPlan.value!.name.toUpperCase(),
      );
      Get.snackbar(
        'Forfait activé',
        'Le plan ${selectedPlan.value!.displayName.isNotEmpty ? selectedPlan.value!.displayName : selectedPlan.value!.name} a été appliqué.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Information',
        'Impossible d’appliquer ce plan pour le moment. Vous pourrez le modifier plus tard.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
      Get.offAllNamed(AppRoutes.home);
    }
  }
}
