import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/services/storage_service.dart';
import '../../../routes/app_routes.dart';

class SplashController extends GetxController {
  final StorageService _storage = Get.find<StorageService>();
  final AuthRepository _authRepo = AuthRepository();

  @override
  void onReady() {
    super.onReady();
    _initializeApp();
  }

  /// Initialize app and determine navigation
  Future<void> _initializeApp() async {
    // Minimum splash display time
    await Future.delayed(const Duration(seconds: 2));

    try {
      final isAuth = await _storage.isAuthenticated();

      if (!isAuth) {
        // Not authenticated → Go to onboarding
        Get.offAllNamed(AppRoutes.onboarding);
        return;
      }

      // Authenticated → Try to load user profile
      try {
        final user = await _authRepo.getCurrentUser();

        // Save user data locally
        await _storage.saveUserId(user.id);

        if (user.currentChurch != null) {
          // User has a church → Go directly to home
          await _storage.saveCurrentChurchId(user.currentChurch!.id);
          Get.offAllNamed(AppRoutes.home);
        } else {
          // User exists but no church → Church setup
          Get.offAllNamed(AppRoutes.churchSetup);
        }
      } catch (e) {
        // Token might be expired or invalid
        debugPrint('Auth check failed: $e');
        await _storage.clearAll();
        Get.offAllNamed(AppRoutes.onboarding);
      }
    } catch (e) {
      debugPrint('Splash error: $e');
      Get.offAllNamed(AppRoutes.onboarding);
    }
  }
}
