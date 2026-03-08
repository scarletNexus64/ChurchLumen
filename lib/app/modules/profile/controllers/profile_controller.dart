import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/services/storage_service.dart';
import '../../../routes/app_routes.dart';

class ProfileController extends GetxController {
  final AuthRepository _authRepo = AuthRepository();
  final StorageService _storage = Get.find<StorageService>();

  // User data
  final Rx<UserModel?> user = Rx<UserModel?>(null);

  // Edit form controllers
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final cityController = TextEditingController();
  final countryController = TextEditingController();
  final addressController = TextEditingController();

  // Loading
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    cityController.dispose();
    countryController.dispose();
    addressController.dispose();
    super.onClose();
  }

  /// Load user profile from API
  Future<void> loadProfile() async {
    try {
      isLoading.value = true;
      user.value = await _authRepo.getCurrentUser();
      _populateForm();
    } catch (e) {
      debugPrint('Error loading profile: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Populate form fields from user data
  void _populateForm() {
    if (user.value != null) {
      nameController.text = user.value!.name;
      emailController.text = user.value!.email ?? '';
      cityController.text = user.value!.city ?? '';
      countryController.text = user.value!.country ?? '';
      addressController.text = user.value!.address ?? '';
    }
  }

  /// Save profile changes
  Future<void> saveProfile() async {
    try {
      isSaving.value = true;

      final data = {
        'name': nameController.text.trim(),
        'email': emailController.text.trim().isEmpty
            ? null
            : emailController.text.trim(),
        'city': cityController.text.trim(),
        'country': countryController.text.trim(),
        'address': addressController.text.trim(),
      };

      // Remove null values
      data.removeWhere((key, value) => value == null);

      user.value = await _authRepo.updateProfile(data);

      Get.snackbar(
        'Succès',
        'Profil mis à jour',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Erreur',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isSaving.value = false;
    }
  }

  /// Logout
  Future<void> logout() async {
    await _storage.clearAll();
    user.value = null;
    Get.offAllNamed(AppRoutes.login);
  }

  /// Delete account
  Future<void> deleteAccount() async {
    try {
      isLoading.value = true;
      await _authRepo.deleteAccount();
      await _storage.clearAll();
      user.value = null;

      Get.snackbar(
        'Compte supprimé',
        'Votre compte a été supprimé',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      Get.offAllNamed(AppRoutes.login);
    } catch (e) {
      Get.snackbar(
        'Erreur',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Get user role display
  String get roleDisplay {
    if (user.value == null) return '';
    if (user.value!.isSuperAdmin) return 'Super Admin';
    if (user.value!.isOwner) return 'Propriétaire';
    if (user.value!.isAdmin) return 'Administrateur';
    return 'Membre';
  }

  /// Get church count
  int get churchCount => user.value?.churchRoles.length ?? 0;
}
