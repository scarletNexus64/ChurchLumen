import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get/get.dart';

import '../../core/values/app_values.dart';

/// Secure Storage Service for sensitive data
class StorageService extends GetxService {
  late FlutterSecureStorage _secureStorage;
  late SharedPreferences _prefs;

  /// Initialize storage services
  Future<StorageService> init() async {
    _secureStorage = const FlutterSecureStorage();
    _prefs = await SharedPreferences.getInstance();
    return this;
  }

  // ==================== SECURE STORAGE ====================
  // For sensitive data like tokens

  /// Save token securely
  Future<void> saveToken(String token) async {
    await _secureStorage.write(key: AppValues.keyToken, value: token);
  }

  /// Get token
  Future<String?> getToken() async {
    return await _secureStorage.read(key: AppValues.keyToken);
  }

  /// Save refresh token securely
  Future<void> saveRefreshToken(String token) async {
    await _secureStorage.write(key: AppValues.keyRefreshToken, value: token);
  }

  /// Get refresh token
  Future<String?> getRefreshToken() async {
    return await _secureStorage.read(key: AppValues.keyRefreshToken);
  }

  /// Clear all secure data
  Future<void> clearSecureData() async {
    await _secureStorage.deleteAll();
  }

  /// Check if user is authenticated
  Future<bool> isAuthenticated() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // ==================== SHARED PREFERENCES ====================
  // For non-sensitive data

  /// Save user ID
  Future<void> saveUserId(String userId) async {
    await _prefs.setString(AppValues.keyUserId, userId);
  }

  /// Get user ID
  String? getUserId() {
    return _prefs.getString(AppValues.keyUserId);
  }

  /// Save current church ID
  Future<void> saveCurrentChurchId(String churchId) async {
    await _prefs.setString(AppValues.keyCurrentChurch, churchId);
  }

  /// Get current church ID
  String? getCurrentChurchId() {
    return _prefs.getString(AppValues.keyCurrentChurch);
  }

  /// Save current user JSON payload
  Future<void> saveCurrentUser(Map<String, dynamic> userJson) async {
    await _prefs.setString(AppValues.keyCurrentUser, jsonEncode(userJson));
  }

  /// Get current user JSON payload
  Map<String, dynamic>? getCurrentUser() {
    final raw = _prefs.getString(AppValues.keyCurrentUser);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {
      // Ignore invalid cache
    }
    return null;
  }

  /// Clear current user cache only
  Future<void> clearCurrentUser() async {
    await _prefs.remove(AppValues.keyCurrentUser);
  }

  /// Save language preference
  Future<void> saveLanguage(String language) async {
    await _prefs.setString(AppValues.keyLanguage, language);
  }

  /// Get language preference
  String getLanguage() {
    return _prefs.getString(AppValues.keyLanguage) ?? 'fr';
  }

  /// Save theme mode
  Future<void> saveThemeMode(String themeMode) async {
    await _prefs.setString(AppValues.keyThemeMode, themeMode);
  }

  /// Get theme mode
  String getThemeMode() {
    return _prefs.getString(AppValues.keyThemeMode) ?? 'light';
  }

  /// Save string value
  Future<void> saveString(String key, String value) async {
    await _prefs.setString(key, value);
  }

  /// Get string value
  String? getString(String key) {
    return _prefs.getString(key);
  }

  /// Save boolean value
  Future<void> saveBool(String key, bool value) async {
    await _prefs.setBool(key, value);
  }

  /// Get boolean value
  bool getBool(String key, {bool defaultValue = false}) {
    return _prefs.getBool(key) ?? defaultValue;
  }

  /// Save integer value
  Future<void> saveInt(String key, int value) async {
    await _prefs.setInt(key, value);
  }

  /// Get integer value
  int getInt(String key, {int defaultValue = 0}) {
    return _prefs.getInt(key) ?? defaultValue;
  }

  /// Clear all non-secure data
  Future<void> clearPreferences() async {
    await _prefs.clear();
  }

  /// Clear all data (secure + preferences)
  Future<void> clearAll() async {
    await clearSecureData();
    await clearPreferences();
  }

  /// Remove specific key
  Future<void> remove(String key) async {
    await _prefs.remove(key);
    try {
      await _secureStorage.delete(key: key);
    } catch (e) {
      // Key might not exist in secure storage
    }
  }
}
