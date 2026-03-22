import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/utils/app_config.dart';
import '../../../data/demo/demo_data.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/services/session_service.dart';
import '../../../routes/app_routes.dart';

class SplashController extends GetxController {
  final SessionService _session = Get.find<SessionService>();
  final AuthRepository _authRepo = AuthRepository();
  final AppConfig _config = AppConfig();
  bool _hasNavigated = false;
  bool _isBootstrapping = false;

  @override
  void onInit() {
    super.onInit();
    _initializeApp();
  }

  /// Initialize app and determine navigation
  Future<void> _initializeApp() async {
    if (_isBootstrapping) return;
    _isBootstrapping = true;

    // Minimum splash display time
    await Future.delayed(const Duration(seconds: 2));

    try {
      // Guard against infinite loading if a plugin/network call hangs
      await _bootstrapFlow().timeout(const Duration(seconds: 15));
    } on TimeoutException catch (e) {
      debugPrint('Splash timeout: $e');
      await _fallbackFromCache();
    } catch (e) {
      debugPrint('Splash error: $e');
      await _fallbackFromCache();
    } finally {
      _isBootstrapping = false;
    }
  }

  Future<void> _bootstrapFlow() async {
    if (_config.isDemoMode) {
      await _bootstrapDemoMode();
      _safeNavigate(AppRoutes.home);
      return;
    }

    await _session.hydrate();
    final isAuth = _session.isAuthenticated.value;

    if (!isAuth) {
      // Not authenticated → Go to onboarding
      _safeNavigate(AppRoutes.onboarding);
      return;
    }

    // Fast path from local cache to avoid unnecessary round-trips on app open
    final cachedUser = _session.currentUser.value;
    if (cachedUser?.currentChurch != null) {
      await _session.setCurrentChurchId(cachedUser!.currentChurch!.id);
      _safeNavigate(AppRoutes.home);
      return;
    }

    // Authenticated → Try to load user profile
    try {
      final user = await _authRepo.getCurrentUser().timeout(
            const Duration(seconds: 8),
          );

      await _session.setCurrentUser(user);

      if (user.currentChurch != null) {
        _safeNavigate(AppRoutes.home);
      } else {
        // User exists but no church → Church setup
        _safeNavigate(AppRoutes.churchSetup);
      }
    } catch (e) {
      // Token might be expired or invalid
      debugPrint('Auth check failed: $e');
      await _session.clearSession();
      _safeNavigate(AppRoutes.onboarding);
    }
  }

  Future<void> _fallbackFromCache() async {
    if (_config.isDemoMode) {
      await _bootstrapDemoMode();
      _safeNavigate(AppRoutes.home);
      return;
    }
    final cachedUser = _session.currentUser.value;
    if (cachedUser?.currentChurch != null) {
      await _session.setCurrentChurchId(cachedUser!.currentChurch!.id);
      _safeNavigate(AppRoutes.home);
      return;
    }
    _safeNavigate(AppRoutes.onboarding);
  }

  void _safeNavigate(String route) {
    if (_hasNavigated) return;
    _hasNavigated = true;
    if (Get.currentRoute != route) {
      Get.offAllNamed(route);
    }
  }

  Future<void> _bootstrapDemoMode() async {
    final user = DemoData.demoUser();
    await _session.saveTokens(
      accessToken: 'demo-access-token',
      refreshToken: 'demo-refresh-token',
    );
    await _session.setCurrentUser(user);
    await _session.setCurrentChurchId(user.currentChurch?.id);
  }
}
