import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart' as dio;
import '../../../core/utils/app_config.dart';
import '../../../data/demo/demo_data.dart';
import '../../../data/models/notification_preferences_model.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/services/session_service.dart';
import '../../../routes/app_routes.dart';

class ProfileController extends GetxController {
  final AuthRepository _authRepo = AuthRepository();
  final SessionService _session = Get.find<SessionService>();
  final AppConfig _config = AppConfig();

  // User data
  final Rx<UserModel?> user = Rx<UserModel?>(null);

  // Edit form controllers
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final cityController = TextEditingController();
  final countryController = TextEditingController();
  final addressController = TextEditingController();
  final pictureUrlController = TextEditingController();

  // Loading
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;
  final RxBool isSavingNotificationPreferences = false.obs;
  final RxnString selectedImagePath = RxnString();
  final Rx<NotificationPreferencesModel> notificationPreferences =
      const NotificationPreferencesModel().obs;

  // Profile context
  final RxBool isMyProfile = true.obs;

  @override
  void onInit() {
    super.onInit();
    final String? userId =
        Get.arguments is String ? Get.arguments as String : null;
    loadProfile(userId);
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    cityController.dispose();
    countryController.dispose();
    addressController.dispose();
    pictureUrlController.dispose();
    super.onClose();
  }

  /// Load user profile from API
  Future<void> loadProfile([String? userId]) async {
    try {
      isLoading.value = true;
      await _session.hydrate();

      if (_config.isDemoMode) {
        final demoUser = DemoData.demoUser();
        user.value = demoUser;
        notificationPreferences.value = demoUser.notificationPreferences;
        await _session.setCurrentUser(demoUser);
        await _session.setCurrentChurchId(demoUser.currentChurch?.id);
        isMyProfile.value = userId == null || userId == demoUser.id;
        _populateForm();
        return;
      }

      final myUser = _session.currentUser.value;
      final myUserId = myUser?.id;

      if (userId == null || userId == myUserId) {
        isMyProfile.value = true;
        if (myUser != null) {
          user.value = myUser;
          notificationPreferences.value = myUser.notificationPreferences;
          _populateForm();
        }

        // Update in background
        _authRepo.getCurrentUser().then((userObj) async {
          user.value = userObj;
          notificationPreferences.value = userObj.notificationPreferences;
          await _session.setCurrentUser(userObj);
          _populateForm();
        }).catchError((e) {
          debugPrint('Erreur background load profile: $e');
        });
      } else {
        isMyProfile.value = false;
        // Load another user's profile (using the repository)
        // Note: Assuming AuthRepository has a way to get another user by ID,
        // or we use a general user repository.
        try {
          final otherUser = await _authRepo.getUserById(userId);
          user.value = otherUser;
          notificationPreferences.value = otherUser.notificationPreferences;
        } catch (e) {
          debugPrint('Error loading other user profile: $e');
          Get.snackbar(
            "Erreur",
            "Impossible de charger ce profil",
            snackPosition: SnackPosition.BOTTOM,
          );
        }
      }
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
      pictureUrlController.text = user.value!.pictureUrl ?? '';
    }
  }

  Future<void> pickProfileImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (file == null) return;
    selectedImagePath.value = file.path;
  }

  /// Save profile changes
  Future<void> saveProfile() async {
    if (_config.isDemoMode) {
      final current = user.value;
      if (current == null) return;
      final updated = current.copyWith(
        name: nameController.text.trim(),
        email: emailController.text.trim().isEmpty
            ? null
            : emailController.text.trim(),
        city: cityController.text.trim(),
        country: countryController.text.trim(),
        address: addressController.text.trim(),
        pictureUrl: pictureUrlController.text.trim().isEmpty
            ? current.pictureUrl
            : pictureUrlController.text.trim(),
      );
      user.value = updated;
      await _session.setCurrentUser(updated);
      Get.snackbar(
        'Succès',
        'Profil demo mis à jour',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      return;
    }

    try {
      isSaving.value = true;
      final data = <String, dynamic>{
        'name': nameController.text.trim(),
        'email': emailController.text.trim().isEmpty
            ? null
            : emailController.text.trim(),
        'city': cityController.text.trim(),
        'country': countryController.text.trim(),
        'address': addressController.text.trim(),
        'picture_url': pictureUrlController.text.trim().isEmpty
            ? null
            : pictureUrlController.text.trim(),
      };

      // Remove null values
      data.removeWhere((key, value) => value == null);

      final payload = selectedImagePath.value != null
          ? dio.FormData.fromMap({
              ...data,
              'picture': await dio.MultipartFile.fromFile(
                selectedImagePath.value!,
              ),
            })
          : data;

      user.value = await _authRepo.updateProfile(payload);
      await _session.setCurrentUser(user.value!);
      selectedImagePath.value = null;
      pictureUrlController.text =
          user.value!.pictureUrl ?? pictureUrlController.text;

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

  Future<void> updateNotificationPreference(String key, bool value) async {
    if (!isMyProfile.value || isSavingNotificationPreferences.value) return;

    final previous = notificationPreferences.value;
    final optimistic = previous.setValue(key, value);
    notificationPreferences.value = optimistic;

    try {
      isSavingNotificationPreferences.value = true;
      if (_config.isDemoMode) {
        notificationPreferences.value = optimistic;
        if (user.value != null) {
          final updatedUser =
              user.value!.copyWith(notificationPreferences: optimistic);
          user.value = updatedUser;
          await _session.setCurrentUser(updatedUser);
        }
        return;
      }
      final updated = await _authRepo.updateNotificationPreferences({
        key: value,
      });
      notificationPreferences.value = updated;
      if (user.value != null) {
        final updatedUser =
            user.value!.copyWith(notificationPreferences: updated);
        user.value = updatedUser;
        await _session.setCurrentUser(updatedUser);
      }
    } catch (e) {
      notificationPreferences.value = previous;
      Get.snackbar(
        'Erreur',
        'Impossible de mettre a jour vos preferences de notifications.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isSavingNotificationPreferences.value = false;
    }
  }

  /// Logout
  Future<void> logout() async {
    if (_config.isDemoMode) {
      await _session.clearSession();
      final demoUser = DemoData.demoUser();
      await _session.saveTokens(
        accessToken: 'demo-access-token',
        refreshToken: 'demo-refresh-token',
      );
      await _session.setCurrentUser(demoUser);
      await _session.setCurrentChurchId(demoUser.currentChurch?.id);
      Get.offAllNamed(AppRoutes.home);
      return;
    }
    await _session.clearSession();
    user.value = null;
    Get.offAllNamed(AppRoutes.login);
  }

  /// Delete account
  Future<void> deleteAccount() async {
    try {
      isLoading.value = true;
      await _authRepo.deleteAccount();
      await _session.clearSession();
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
