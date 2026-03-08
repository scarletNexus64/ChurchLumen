import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Application Configuration
class AppConfig {
  // Singleton pattern
  static final AppConfig _instance = AppConfig._internal();
  factory AppConfig() => _instance;
  AppConfig._internal();

  // Environment variables
  late String apiBaseUrl;
  late String wsBaseUrl;
  late int apiTimeout;
  late bool debugMode;

  /// Initialize configuration from .env file
  Future<void> initialize() async {
    await dotenv.load(fileName: '.env');

    apiBaseUrl = dotenv.env['API_BASE_URL'] ?? 'http://localhost:8000';
    wsBaseUrl = dotenv.env['WS_BASE_URL'] ?? 'ws://localhost:8000';
    apiTimeout = int.tryParse(dotenv.env['API_TIMEOUT'] ?? '30000') ?? 30000;
    debugMode = dotenv.env['DEBUG_MODE']?.toLowerCase() == 'true';
  }

  /// Get full API URL with endpoint
  String getApiUrl(String endpoint) {
    return '$apiBaseUrl/api$endpoint';
  }

  /// Get WebSocket URL with path
  String getWsUrl(String path) {
    return '$wsBaseUrl/ws$path';
  }

  /// Check if debug mode is enabled
  bool get isDebugMode => debugMode;
}
