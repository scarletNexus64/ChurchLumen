import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response, FormData, MultipartFile;

import '../../core/utils/app_config.dart';
import '../../core/values/app_values.dart';
import 'storage_service.dart';

/// API Service for HTTP requests
class ApiService extends GetxService {
  late Dio _dio;
  final _config = AppConfig();
  final _storage = Get.find<StorageService>();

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
          print('🌐 REQUEST[${options.method}] => ${options.uri}');
          print('Headers: ${options.headers}');
          print('Data: ${options.data}');
        }

        return handler.next(options);
      },
      onResponse: (response, handler) {
        if (_config.isDebugMode) {
          print(
              '✅ RESPONSE[${response.statusCode}] => ${response.requestOptions.uri}');
          print('Data: ${response.data}');
        }
        return handler.next(response);
      },
      onError: (error, handler) async {
        if (_config.isDebugMode) {
          print('❌ ERROR[${error.response?.statusCode}] => ${error.message}');
          print('Response: ${error.response?.data}');
        }

        // Handle 401 Unauthorized - Token expired
        if (error.response?.statusCode == 401) {
          final refreshed = await _refreshToken();
          if (refreshed) {
            // Retry the request with new token
            return handler.resolve(await _retry(error.requestOptions));
          } else {
            // Refresh failed, logout user
            await _storage.clearAll();
            Get.offAllNamed('/login');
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
        '/api/auth/refresh/',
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
          MapEntry(
            fileKey,
            await MultipartFile.fromFile(path),
          ),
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
        options: Options(
          headers: {'Content-Type': 'multipart/form-data'},
        ),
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

        if (statusCode != null) {
          switch (statusCode) {
            case 400:
              errorMessage = data['message'] ?? 'Requête invalide';
              break;
            case 401:
              errorMessage = 'Session expirée, veuillez vous reconnecter';
              break;
            case 403:
              errorMessage = 'Accès refusé';
              break;
            case 404:
              errorMessage = 'Ressource non trouvée';
              break;
            case 500:
              errorMessage = 'Erreur serveur';
              break;
            default:
              errorMessage = data?['message'] ?? 'Erreur $statusCode';
          }
        }
        break;

      case DioExceptionType.cancel:
        errorMessage = 'Requête annulée';
        break;

      case DioExceptionType.connectionError:
        errorMessage = 'Pas de connexion Internet';
        break;

      default:
        errorMessage = error.message ?? 'Une erreur s\'est produite';
    }

    return errorMessage;
  }

  /// Get Dio instance (for advanced usage)
  Dio get dio => _dio;
}
