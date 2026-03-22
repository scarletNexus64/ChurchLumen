import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Application Configuration
class AppConfig {
  static const String _apiBaseUrlDefine = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );
  static const String _wsBaseUrlDefine = String.fromEnvironment(
    'WS_BASE_URL',
    defaultValue: '',
  );
  static const String _apiTimeoutDefine = String.fromEnvironment(
    'API_TIMEOUT',
    defaultValue: '',
  );
  static const String _debugModeDefine = String.fromEnvironment(
    'DEBUG_MODE',
    defaultValue: '',
  );
  static const String _demoModeDefine = String.fromEnvironment(
    'DEMO_MODE',
    defaultValue: '',
  );

  // Singleton pattern
  static final AppConfig _instance = AppConfig._internal();
  factory AppConfig() => _instance;
  AppConfig._internal();

  // Environment variables
  late String apiBaseUrl;
  late String wsBaseUrl;
  late int apiTimeout;
  late bool debugMode;
  late bool demoMode;

  /// Initialize configuration from .env file
  Future<void> initialize() async {
    try {
      await dotenv.load(fileName: '.env');
    } catch (_) {
      // Allow release builds to keep running even if the asset is missing.
    }

    apiBaseUrl = _normalizeBaseUrl(
      _firstNonEmpty([
            _apiBaseUrlDefine,
            _dotenvValue('API_BASE_URL'),
            _defaultApiBaseUrl(),
          ]) ??
          _defaultApiBaseUrl(),
    );

    wsBaseUrl = _normalizeBaseUrl(
      _firstNonEmpty([
            _wsBaseUrlDefine,
            _dotenvValue('WS_BASE_URL'),
            _deriveWsBaseUrl(apiBaseUrl),
          ]) ??
          _deriveWsBaseUrl(apiBaseUrl),
    );

    apiTimeout = int.tryParse(
          _firstNonEmpty([
                _apiTimeoutDefine,
                _dotenvValue('API_TIMEOUT'),
                '30000',
              ]) ??
              '30000',
        ) ??
        30000;

    debugMode = (_firstNonEmpty([
                  _debugModeDefine,
                  _dotenvValue('DEBUG_MODE'),
                  kDebugMode.toString(),
                ]) ??
                'false')
            .toLowerCase() ==
        'true';

    demoMode = (_firstNonEmpty([
                  _demoModeDefine,
                  _dotenvValue('DEMO_MODE'),
                  'false',
                ]) ??
                'false')
            .toLowerCase() ==
        'true';
  }

  /// Get full API URL with endpoint
  String getApiUrl(String endpoint) {
    return '$apiBaseUrl/api$endpoint';
  }

  /// Format media URL (handles relative paths from backend)
  String formatMediaUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http')) return path;

    // Ensure path starts with / if it doesn't
    final String normalizedPath = path.startsWith('/') ? path : '/$path';
    return '$apiBaseUrl$normalizedPath';
  }

  /// Get WebSocket URL with path
  String getWsUrl(String path) {
    return '$wsBaseUrl/ws$path';
  }

  /// Check if debug mode is enabled
  bool get isDebugMode => debugMode;
  bool get isDemoMode => demoMode;

  String? get apiHost => Uri.tryParse(apiBaseUrl)?.host;

  bool get usesLoopbackApiHost {
    final host = apiHost;
    return host == 'localhost' || host == '127.0.0.1' || host == '10.0.2.2';
  }

  String _defaultApiBaseUrl() {
    if (kIsWeb) return 'http://localhost:8000';

    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'http://10.0.2.2:8000',
      _ => 'http://localhost:8000',
    };
  }

  String _deriveWsBaseUrl(String apiUrl) {
    final uri = Uri.tryParse(apiUrl);
    if (uri == null || uri.host.isEmpty) {
      return 'ws://localhost:8000';
    }

    final wsScheme = uri.scheme == 'https' ? 'wss' : 'ws';
    return uri.replace(scheme: wsScheme, path: '', query: '').toString();
  }

  String? _firstNonEmpty(List<String?> values) {
    for (final value in values) {
      final normalized = value?.trim();
      if (normalized != null && normalized.isNotEmpty) {
        return normalized;
      }
    }
    return null;
  }

  String _normalizeBaseUrl(String value) {
    return value.trim().replaceFirst(RegExp(r'/$'), '');
  }

  String? _dotenvValue(String key) {
    try {
      return dotenv.env[key];
    } catch (_) {
      return null;
    }
  }
}
