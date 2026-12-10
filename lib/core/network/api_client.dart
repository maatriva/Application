import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../config/api_config.dart';
import '../errors/api_exception.dart';
import '../storage/secure_storage_service.dart';
import '../utils/app_log.dart';
import 'network_diagnostic.dart';

/// Interceptor that appends JWT token credentials to authorized request headers.
class AuthInterceptor extends Interceptor {
  final SecureStorageService _secureStorage;

  AuthInterceptor(this._secureStorage);

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final requireAuth = options.extra['requireAuth'] ?? true;
    if (requireAuth) {
      final token = await _secureStorage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    return super.onRequest(options, handler);
  }
}

/// Interceptor that handles 401 Session Expiration errors, fetches renewed token, and replays requests.
/// Uses single-flight concurrency synchronization: concurrent 401s await the same refresh future.
class RefreshTokenInterceptor extends Interceptor {
  final Dio _dio;
  final SecureStorageService _secureStorage;

  // Single-flight refresh state
  static Future<String?>? _ongoingRefreshFuture;
  static bool _isSessionExpiredHandled = false;

  RefreshTokenInterceptor(this._dio, this._secureStorage);

  static void resetSessionExpiredGuard() {
    _isSessionExpiredHandled = false;
    _ongoingRefreshFuture = null;
  }

  static Future<void> _handleSessionExpiredOnceStatic(
    SecureStorageService secureStorage,
  ) async {
    if (_isSessionExpiredHandled) return;
    _isSessionExpiredHandled = true;
    try {
      await secureStorage.clearSession();
    } catch (_) {}
    ApiClient.onSessionExpired?.call();
  }

  /// Shared single-flight refresh entrypoint used by both Dio HTTP interceptors
  /// and WebSocketService so rotated refresh tokens never race across callers.
  static Future<String?> performSingleFlightRefresh({
    required SecureStorageService secureStorage,
    required String apiBaseUrl,
    Dio? baseDio,
  }) async {
    _ongoingRefreshFuture ??= _executeTokenRefreshStatic(
      secureStorage: secureStorage,
      apiBaseUrl: apiBaseUrl,
      baseDio: baseDio,
    );
    return await _ongoingRefreshFuture;
  }

  static Future<String?> _executeTokenRefreshStatic({
    required SecureStorageService secureStorage,
    required String apiBaseUrl,
    Dio? baseDio,
  }) async {
    try {
      final refreshToken = await secureStorage.getRefreshToken();
      if (refreshToken == null || refreshToken.trim().isEmpty) {
        await _handleSessionExpiredOnceStatic(secureStorage);
        return null;
      }

      // Dedicated Dio clone to bypass interceptors during token update
      final cleanBase = apiBaseUrl.replaceAll(RegExp(r'/+$'), '');
      final refreshBase =
          cleanBase.endsWith('/api') ? cleanBase : '$cleanBase/api';
      final refreshDio = Dio(
        BaseOptions(
          baseUrl: refreshBase,
          connectTimeout:
              baseDio?.options.connectTimeout ?? const Duration(seconds: 15),
          receiveTimeout:
              baseDio?.options.receiveTimeout ?? const Duration(seconds: 15),
        ),
      );
      if (baseDio != null) {
        refreshDio.httpClientAdapter = baseDio.httpClientAdapter;
      }

      final response = await refreshDio.post(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );

      if (response.statusCode == 200) {
        final dynamic responseData = response.data;
        final Map<String, dynamic> responseMap =
            responseData is Map<String, dynamic>
            ? responseData
            : (responseData is String
                  ? jsonDecode(responseData) as Map<String, dynamic>
                  : Map<String, dynamic>.from(responseData as Map));

        String? newAccessToken;
        String? newRefreshToken;

        if (responseMap.containsKey('data') && responseMap['data'] is Map) {
          final dataMap = responseMap['data'] as Map;
          newAccessToken =
              dataMap['accessToken'] as String? ?? dataMap['token'] as String?;
          newRefreshToken = dataMap['refreshToken'] as String? ?? refreshToken;
        } else {
          newAccessToken =
              responseMap['accessToken'] as String? ??
              responseMap['token'] as String?;
          newRefreshToken =
              responseMap['refreshToken'] as String? ?? refreshToken;
        }

        if (newAccessToken == null || newAccessToken.isEmpty) {
          await _handleSessionExpiredOnceStatic(secureStorage);
          return null;
        }

        final userId = await secureStorage.getUserId() ?? '';
        final userRole = await secureStorage.getUserRole() ?? 'PARENT';
        final userEmail = await secureStorage.getUserEmail();

        await secureStorage.saveSession(
          accessToken: newAccessToken,
          refreshToken: newRefreshToken,
          userId: userId,
          userRole: userRole,
          userEmail: userEmail,
        );

        _isSessionExpiredHandled = false;
        AppLog.d(
          'Token refreshed successfully via single-flight refresh.',
          tag: 'REFRESH',
        );
        return newAccessToken;
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        await _handleSessionExpiredOnceStatic(secureStorage);
        return null;
      } else {
        AppLog.w(
          'Single-flight token refresh returned status ${response.statusCode}',
          tag: 'REFRESH',
        );
        return null;
      }
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      AppLog.w(
        'Single-flight token refresh DioException (status=$statusCode): $e',
        tag: 'REFRESH',
      );
      if (statusCode == 401 || statusCode == 403) {
        await _handleSessionExpiredOnceStatic(secureStorage);
      }
      return null;
    } catch (e) {
      AppLog.w('Single-flight token refresh failed: $e', tag: 'REFRESH');
      return null;
    } finally {
      _ongoingRefreshFuture = null;
    }
  }

  Future<String?> _executeTokenRefresh() {
    return _executeTokenRefreshStatic(
      secureStorage: _secureStorage,
      apiBaseUrl: _dio.options.baseUrl,
      baseDio: _dio,
    );
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final responseBody = err.response?.data.toString().toLowerCase() ?? '';
    final isAuthError =
        err.response?.statusCode == 401 ||
        (err.response?.statusCode == 403 &&
            (responseBody.contains('token expired') ||
                responseBody.contains('jwt')));

    if (isAuthError) {
      final requestOptions = err.requestOptions;
      // Prevent infinite loops on auth specific paths
      if (requestOptions.path.contains('/auth/login') ||
          requestOptions.path.contains('/auth/refresh')) {
        return super.onError(err, handler);
      }

      // Single-flight refresh: exactly one refresh call executes, others await the same future
      _ongoingRefreshFuture ??= _executeTokenRefresh();
      final newAccessToken = await _ongoingRefreshFuture;

      if (newAccessToken != null && newAccessToken.isNotEmpty) {
        try {
          // Re-auth request headers
          requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';

          // Replay cloned network query
          final responseCloned = await _dio.request(
            requestOptions.path,
            data: requestOptions.data,
            queryParameters: requestOptions.queryParameters,
            options: Options(
              method: requestOptions.method,
              headers: requestOptions.headers,
            ),
          );
          return handler.resolve(responseCloned);
        } catch (replayErr) {
          if (replayErr is DioException) {
            return super.onError(replayErr, handler);
          }
        }
      }
    }
    return super.onError(err, handler);
  }
}

/// Helper Interceptor that logs HTTP requests, responses, and errors in debug mode with redaction.
class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      AppLog.d(
        '--> [HTTP REQUEST] ${options.method} ${options.uri}',
        tag: 'HTTP',
      );
      if (options.data != null) {
        AppLog.d('Body: ${options.data}', tag: 'HTTP');
      }
    }
    return super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      AppLog.d(
        '<-- [HTTP RESPONSE] ${response.statusCode} ${response.requestOptions.uri}',
        tag: 'HTTP',
      );
    }
    return super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      AppLog.w(
        '<-- [HTTP ERROR] ${err.response?.statusCode} ${err.requestOptions.uri}',
        tag: 'HTTP',
      );
      AppLog.w('Type: ${err.type} Message: ${err.message}', tag: 'HTTP');
    }
    return super.onError(err, handler);
  }
}

typedef SessionExpiredCallback = void Function();

/// Secure network provider linking HTTP queries to Cloud Backend using Dio.
class ApiClient {
  static SessionExpiredCallback? onSessionExpired;

  static void resetSessionExpiredGuard() {
    RefreshTokenInterceptor.resetSessionExpiredGuard();
  }

  final Dio _dio;
  final SecureStorageService _secureStorage;
  bool _backendInitialized = false;

  String get baseUrl => _dio.options.baseUrl;

  void setBaseUrl(String newUrl) {
    _dio.options.baseUrl = newUrl;
    _backendInitialized = false; // Force recheck health of the new endpoint
  }

  ApiClient({required String baseUrl, required this._secureStorage, Dio? dio})
    : _dio = dio ?? Dio() {
    _dio.options.baseUrl = baseUrl.isNotEmpty ? baseUrl : ApiConfig.baseUrl;
    _dio.options.connectTimeout = const Duration(
      milliseconds: ApiConfig.connectTimeout,
    );
    _dio.options.receiveTimeout = const Duration(
      milliseconds: ApiConfig.receiveTimeout,
    );
    _dio.options.sendTimeout = const Duration(
      milliseconds: ApiConfig.sendTimeout,
    );
    _dio.options.headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    _dio.interceptors.addAll([
      AuthInterceptor(_secureStorage),
      RefreshTokenInterceptor(_dio, _secureStorage),
      if (kDebugMode) LoggingInterceptor(),
    ]);

    ApiConfig.logActiveBaseUrl();
  }

  Future<void> ensureBackendReady() async {
    if (_backendInitialized || ApiConfig.isTesting) {
      _backendInitialized = true;
      return;
    }

    final currentBase = _dio.options.baseUrl;

    // 1. Fast primary health check with 2s timeout
    try {
      final healthDio = Dio(
        BaseOptions(
          baseUrl: currentBase,
          connectTimeout: const Duration(milliseconds: 2000),
          receiveTimeout: const Duration(milliseconds: 2000),
        ),
      );
      final response = await healthDio.get('/health');
      if (response.statusCode == 200) {
        _backendInitialized = true;
        return;
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint(
          '[Network] Primary backend health check failed at $currentBase: $e',
        );
      }
    }

    // 2. Skip dev fallbacks if in prod/staging OR if URL was explicitly configured by user/environment
    if (ApiConfig.environment != AppEnv.dev || ApiConfig.hasExplicitOverride) {
      if (kDebugMode) {
        debugPrint(
          '[Network] ⚠️ Unable to connect to backend at $currentBase.\n'
          'If testing on a physical device, launch with:\n'
          '  flutter run --dart-define=API_BASE_URL=http://<YOUR-PC-IP>:3000/api\n'
          'or use the "Server IP" configuration on the Login Screen.',
        );
      }
      _backendInitialized = true;
      return;
    }

    // 3. Selective dev fallback candidates based on target platform
    final List<String> fallbackCandidates =
        defaultTargetPlatform == TargetPlatform.android
        ? [ApiConfig.devWebBaseUrl, ApiConfig.devAndroidEmulatorBaseUrl]
        : [ApiConfig.devWebBaseUrl];

    for (final fallbackCandidate in fallbackCandidates) {
      if (fallbackCandidate == currentBase) continue;
      try {
        if (kDebugMode) {
          debugPrint(
            '[Network] Attempting dev fallback health check at $fallbackCandidate...',
          );
        }
        final testDio = Dio(
          BaseOptions(
            baseUrl: fallbackCandidate,
            connectTimeout: const Duration(milliseconds: 1000),
            receiveTimeout: const Duration(milliseconds: 1000),
          ),
        );
        final res = await testDio.get('/health');
        if (res.statusCode == 200) {
          debugPrint(
            '[Network] ✓ Discovered reachable backend server at $fallbackCandidate!',
          );
          if (kDebugMode) {
            ApiConfig.setCustomBaseUrl(fallbackCandidate);
          }
          setBaseUrl(fallbackCandidate);
          _backendInitialized = true;
          return;
        }
      } catch (_) {}
    }

    if (kDebugMode) {
      debugPrint(
        '[Network] ⚠️ Backend unreachable at $currentBase.\n'
        'If running on a physical Android device:\n'
        '- Launch with: flutter run --dart-define=API_BASE_URL=http://<YOUR-PC-IP>:3000/api\n'
        '- Or long-press the logo on the Login screen and enter your PC\'s Wi-Fi IP (or http://localhost:3000 with adb reverse).',
      );
    }

    _backendInitialized =
        true; // Mark initialized to avoid blocking auth calls permanently
  }

  Future<dynamic> get(
    String path, {
    bool requireAuth = true,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      if (path != '/health') {
        await ensureBackendReady();
      }
      final response = await _dio.get(
        path,
        queryParameters: queryParameters,
        options: Options(extra: {'requireAuth': requireAuth}),
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<dynamic> post(
    String path, {
    dynamic body,
    bool requireAuth = true,
  }) async {
    try {
      if (path != '/health') {
        await ensureBackendReady();
      }
      final response = await _dio.post(
        path,
        data: body,
        options: Options(extra: {'requireAuth': requireAuth}),
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<dynamic> put(
    String path, {
    dynamic body,
    bool requireAuth = true,
  }) async {
    try {
      if (path != '/health') {
        await ensureBackendReady();
      }
      final response = await _dio.put(
        path,
        data: body,
        options: Options(extra: {'requireAuth': requireAuth}),
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<dynamic> patch(
    String path, {
    dynamic body,
    bool requireAuth = true,
  }) async {
    try {
      if (path != '/health') {
        await ensureBackendReady();
      }
      final response = await _dio.patch(
        path,
        data: body,
        options: Options(extra: {'requireAuth': requireAuth}),
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<dynamic> delete(
    String path, {
    dynamic body,
    Map<String, dynamic>? queryParameters,
    bool requireAuth = true,
  }) async {
    try {
      if (path != '/health') {
        await ensureBackendReady();
      }
      final response = await _dio.delete(
        path,
        data: body,
        queryParameters: queryParameters,
        options: Options(extra: {'requireAuth': requireAuth}),
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Exception _handleDioError(DioException err) {
    if (err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.connectionTimeout ||
        err.error.toString().contains('SocketException') ||
        err.error.toString().contains('Connection refused')) {
      _backendInitialized =
          false; // Reset so next request re-discovers active backend server
    }
    if (kDebugMode) {
      debugPrint(
        'ApiClient._handleDioError: type=${err.type}, message=${err.message}',
      );
    }
    final diagnostic = NetworkDiagnostic.diagnoseDioError(err);
    return ApiException(
      statusCode: diagnostic.statusCode ?? 0,
      message: diagnostic.message,
    );
  }
}
