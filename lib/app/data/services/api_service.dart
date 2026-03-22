import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart' hide Response, FormData, MultipartFile;

import '../../core/utils/app_config.dart';
import '../../routes/app_routes.dart';
import 'session_service.dart';
import 'storage_service.dart';

/// API Service for HTTP requests
class ApiService extends GetxService {
  late Dio _dio;
  final _config = AppConfig();
  final _storage = Get.find<StorageService>();
  final _session = Get.find<SessionService>();

  /// Initialize API service
  Future<ApiService> init() async {
    _dio = Dio(
      BaseOptions(
        baseUrl: _config.apiBaseUrl,
        connectTimeout: Duration(milliseconds: _config.apiTimeout),
        receiveTimeout: Duration(milliseconds: _config.apiTimeout),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Add interceptors
    _dio.interceptors.add(_createInterceptor());

    return this;
  }

  /// Create interceptor for request/response/error handling
  Interceptor _createInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Add authorization token to headers
        final token = await _storage.getToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }

        if (_config.isDebugMode) {
          debugPrint('🌐 REQUEST[${options.method}] => ${options.uri}');
          debugPrint('Headers: ${options.headers}');
          debugPrint('Data: ${options.data}');
        }

        return handler.next(options);
      },
      onResponse: (response, handler) {
        if (_config.isDebugMode) {
          debugPrint(
            '✅ RESPONSE[${response.statusCode}] => ${response.requestOptions.uri}',
          );
          debugPrint('Data: ${response.data}');
        }
        return handler.next(response);
      },
      onError: (error, handler) async {
        if (_config.isDebugMode) {
          debugPrint(
            '❌ ERROR[${error.response?.statusCode}] => ${error.message}',
          );
          debugPrint('Response: ${error.response?.data}');
        }

        // Handle 401 Unauthorized - Token expired
        final requestPath = error.requestOptions.path;
        final isRefreshRequest = requestPath.contains('/auth/refresh/');
        if (error.response?.statusCode == 401 && !isRefreshRequest) {
          final refreshed = await _refreshToken();
          if (refreshed) {
            // Retry the request with new token
            return handler.resolve(await _retry(error.requestOptions));
          } else {
            // Refresh failed, logout user
            await _session.clearSession();
            Get.offAllNamed(AppRoutes.login);
          }
        }

        return handler.next(error);
      },
    );
  }

  /// Refresh JWT token
  Future<bool> _refreshToken() async {
    try {
      final refreshToken = await _storage.getRefreshToken();
      if (refreshToken == null) return false;

      final response = await _dio.post(
        '/auth/refresh/',
        data: {'refresh': refreshToken},
      );

      if (response.statusCode == 200) {
        final newAccessToken = response.data['access'];
        await _storage.saveToken(newAccessToken);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Retry a request after token refresh
  Future<Response> _retry(RequestOptions requestOptions) async {
    final token = await _storage.getToken();
    requestOptions.headers['Authorization'] = 'Bearer $token';

    final options = Options(
      method: requestOptions.method,
      headers: requestOptions.headers,
    );

    return _dio.request(
      requestOptions.path,
      data: requestOptions.data,
      queryParameters: requestOptions.queryParameters,
      options: options,
    );
  }

  // ==================== HTTP METHODS ====================

  /// GET request
  Future<Response> get(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.get(
        endpoint,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// POST request
  Future<Response> post(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.post(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// PUT request
  Future<Response> put(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.put(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// PATCH request
  Future<Response> patch(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.patch(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// DELETE request
  Future<Response> delete(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.delete(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Upload file(s)
  Future<Response> upload(
    String endpoint,
    List<String> filePaths, {
    Map<String, dynamic>? data,
    String fileKey = 'file',
    ProgressCallback? onProgress,
  }) async {
    try {
      final formData = FormData();

      // Add files
      for (var path in filePaths) {
        formData.files.add(
          MapEntry(fileKey, await MultipartFile.fromFile(path)),
        );
      }

      // Add additional data
      if (data != null) {
        data.forEach((key, value) {
          formData.fields.add(MapEntry(key, value.toString()));
        });
      }

      return await _dio.post(
        endpoint,
        data: formData,
        onSendProgress: onProgress,
        options: Options(headers: {'Content-Type': 'multipart/form-data'}),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Download file
  Future<Response> download(
    String endpoint,
    String savePath, {
    ProgressCallback? onProgress,
  }) async {
    try {
      return await _dio.download(
        endpoint,
        savePath,
        onReceiveProgress: onProgress,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ==================== ERROR HANDLING ====================

  /// Handle Dio errors
  String _handleError(DioException error) {
    String errorMessage = 'Une erreur s\'est produite';

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        errorMessage = 'Délai d\'attente dépassé';
        break;

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final data = error.response?.data;
        final extracted = _extractApiErrorMessage(data);

        if (statusCode != null) {
          switch (statusCode) {
            case 400:
              errorMessage =
                  extracted.isNotEmpty ? extracted : 'Requête invalide';
              break;
            case 401:
              errorMessage = extracted.isNotEmpty
                  ? extracted
                  : 'Session expirée, veuillez vous reconnecter';
              break;
            case 403:
              errorMessage = extracted.isNotEmpty ? extracted : 'Accès refusé';
              break;
            case 404:
              errorMessage =
                  extracted.isNotEmpty ? extracted : 'Ressource non trouvée';
              break;
            case 429:
              errorMessage = extracted.isNotEmpty
                  ? extracted
                  : 'Trop de requêtes, réessayez dans quelques secondes';
              break;
            case 500:
              errorMessage =
                  extracted.isNotEmpty ? extracted : 'Erreur serveur';
              break;
            default:
              errorMessage =
                  extracted.isNotEmpty ? extracted : 'Erreur $statusCode';
          }
        }
        break;

      case DioExceptionType.cancel:
        errorMessage = 'Requête annulée';
        break;

      case DioExceptionType.connectionError:
        final host = _config.apiHost ?? _config.apiBaseUrl;
        if (_config.usesLoopbackApiHost) {
          errorMessage =
              'Serveur injoignable ($host). Sur Android, utilisez l\'IP locale du PC ou un domaine public, pas localhost.';
        } else {
          errorMessage = 'Impossible d\'atteindre le serveur ($host)';
        }
        break;

      default:
        errorMessage = error.message ?? 'Une erreur s\'est produite';
    }

    return errorMessage;
  }

  String _extractApiErrorMessage(dynamic data) {
    if (data == null) return '';

    if (data is String && data.trim().isNotEmpty) {
      return data.trim();
    }

    if (data is Map) {
      for (final key in const ['error', 'message', 'detail']) {
        final value = data[key];
        if (value is String && value.trim().isNotEmpty) {
          return value.trim();
        }
      }

      final nonFieldErrors = data['non_field_errors'];
      if (nonFieldErrors is List && nonFieldErrors.isNotEmpty) {
        final first = nonFieldErrors.first;
        if (first is String && first.trim().isNotEmpty) {
          return first.trim();
        }
      }

      for (final entry in data.entries) {
        final value = entry.value;
        if (value is String && value.trim().isNotEmpty) {
          return value.trim();
        }
        if (value is List && value.isNotEmpty) {
          final first = value.first;
          if (first is String && first.trim().isNotEmpty) {
            return first.trim();
          }
        }
      }
    }

    if (data is List && data.isNotEmpty) {
      final first = data.first;
      if (first is String && first.trim().isNotEmpty) {
        return first.trim();
      }
    }

    return '';
  }

  /// Get Dio instance (for advanced usage)
  Dio get dio => _dio;
}
