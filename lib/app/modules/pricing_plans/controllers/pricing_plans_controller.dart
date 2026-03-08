import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/app_routes.dart';

class PricingPlan {
  final String name;
  final String price;
  final String period;
  final String description;
  final List<String> features;
  final bool isPopular;
  final Color color;

  PricingPlan({
    required this.name,
    required this.price,
    required this.period,
    required this.description,
    required this.features,
    this.isPopular = false,
    required this.color,
  });
}

class PricingPlansController extends GetxController {
  final Rx<PricingPlan?> selectedPlan = Rx<PricingPlan?>(null);
  final PageController pageController = PageController(viewportFraction: 0.9);
  final RxInt currentPage = 0.obs;

  // Available pricing plans
  final List<PricingPlan> plans = [
    // STARTER PLAN
    PricingPlan(
      name: 'Starter',
      price: '25 000',
      period: '/mois',
      description: 'Parfait pour les petites églises et groupes de prière',
      color: const Color(0xFF6366F1),
      features: [
        'Jusqu\'à 100 membres',
        'Gestion des contenus (articles, vidéos, audios)',
        'Événements et programmes illimités',
        'Notifications push de base',
        'Chat communautaire',
        'Support email',
        'Stockage 5 GB',
        '1 administrateur',
      ],
    ),

    // PRO PLAN (Most Popular)
    PricingPlan(
      name: 'Pro',
      price: '50 000',
      period: '/mois',
      description: 'Idéal pour les églises en croissance',
      color: const Color(0xFF8B5CF6),
      isPopular: true,
      features: [
        'Jusqu\'à 500 membres',
        'Toutes les fonctionnalités Starter',
        'Streaming vidéo en direct',
        'Gestion des dons et dîmes',
        'Billetterie d\'événements',
        'Témoignages avec modération',
        'Commissions et groupes illimités',
        'Analytics de base',
        'Stockage 20 GB',
        '3 administrateurs',
        'Support prioritaire',
      ],
    ),

    // ENTERPRISE PLAN
    PricingPlan(
      name: 'Enterprise',
      price: '100 000',
      period: '/mois',
      description: 'Pour les grandes églises et réseaux multi-sites',
      color: const Color(0xFFEC4899),
      features: [
        'Membres illimités',
        'Toutes les fonctionnalités Pro',
        'Gestion multi-sites (églises filiales)',
        'Collaboration entre églises',
        'API personnalisée',
        'Analytics avancés et rapports',
        'Streaming HD illimité',
        'Onglet musical (bibliothèque gospel)',
        'Marketing pour artistes gospel',
        'Vente de livres et merchandising',
        'Stockage illimité',
        'Administrateurs illimités',
        'Support 24/7 et formation',
        'Personnalisation avancée',
      ],
    ),
  ];

  @override
  void onInit() {
    super.onInit();
    // Pre-select the Pro plan (most popular) and set initial page
    final popularIndex = plans.indexWhere((plan) => plan.isPopular);
    if (popularIndex != -1) {
      selectedPlan.value = plans[popularIndex];
      currentPage.value = popularIndex;
      // Jump to popular plan on init
      Future.delayed(const Duration(milliseconds: 100), () {
        pageController.jumpToPage(popularIndex);
      });
    }

    // Listen to page changes
    pageController.addListener(() {
      final page = pageController.page?.round() ?? 0;
      if (page != currentPage.value) {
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

  void selectPlan(PricingPlan plan) {
    selectedPlan.value = plan;
  }

  // Show plan details in bottom sheet
  void showPlanDetails(PricingPlan plan) {
    selectedPlan.value = plan;
    // The view will handle showing the bottom sheet
  }

  void skipPricing() {
    // Navigate to home
    Get.offAllNamed(AppRoutes.home);
  }

  void continueWithPlan() {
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

    // TODO: Save selected plan and process payment
    debugPrint('Selected Plan: ${selectedPlan.value!.name}');

    // Navigate to home
    Get.offAllNamed(AppRoutes.home);
  }
}
