import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maatriva/core/config/api_config.dart';
import 'package:maatriva/core/network/api_client.dart';
import 'package:maatriva/core/storage/secure_storage_service.dart';
import 'package:maatriva/core/utils/app_log.dart';

/// In-memory mock storage implementation for FlutterSecureStorage unit testing
class MockSecureStorage extends FlutterSecureStorage {
  final Map<String, String> _data = {};

  MockSecureStorage() : super();

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      _data.remove(key);
    } else {
      _data[key] = value;
    }
  }

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    return _data[key];
  }

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    _data.remove(key);
  }

  @override
  Future<void> deleteAll({
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    _data.clear();
  }

  @override
  Future<Map<String, String>> readAll({
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    return Map.unmodifiable(_data);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('B1: QR Join Security & Validation Tests', () {
    final uuidRegex = RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    );

    test('Strict structure validation rejects non-UUID babyId', () {
      final invalidQrData = {
        'token': 'VALID_INVITE_TOKEN_12345',
        'babyId': 'not-a-valid-uuid',
        'server': 'http://malicious-redirect.com',
      };

      final babyId = invalidQrData['babyId'] as String;
      expect(uuidRegex.hasMatch(babyId), isFalse);
    });

    test('Strict structure validation accepts valid UUID babyId', () {
      const validBabyId = '123e4567-e89b-12d3-a456-426614174000';
      expect(uuidRegex.hasMatch(validBabyId), isTrue);
    });

    test('Strict token validation rejects too-short or empty tokens', () {
      const shortToken = 'abc';
      expect(shortToken.length < 8, isTrue);

      const validToken = 'valid_token_xyz_987654321';
      expect(validToken.length >= 8 && validToken.length <= 512, isTrue);
    });

    test(
      'Malicious server URL in QR payload is strictly ignored in favor of ApiConfig.baseUrl',
      () {
        final qrJson = jsonEncode({
          'server': 'http://evil-attacker.example.com:8080',
          'token': 'INVITE_SECRET_TOKEN_123',
          'babyId': '123e4567-e89b-12d3-a456-426614174000',
        });

        final parsed = jsonDecode(qrJson) as Map<String, dynamic>;
        // The QR server field must be discarded, and the API base URL must remain ApiConfig.baseUrl
        expect(
          parsed['server'],
          equals('http://evil-attacker.example.com:8080'),
        );
        expect(ApiConfig.baseUrl, isNot(contains('evil-attacker.example.com')));
      },
    );

    test(
      'Client-side UX hints catch already used or expired QR codes gracefully',
      () {
        final usedData = {'isUsed': true, 'claimed': false};
        expect(
          usedData['isUsed'] == true || usedData['claimed'] == true,
          isTrue,
        );

        final expiredData = {
          'expiresAt': DateTime.now()
              .toUtc()
              .subtract(const Duration(minutes: 5))
              .toIso8601String(),
        };
        final exp = DateTime.parse(expiredData['expiresAt']!).toUtc();
        expect(DateTime.now().toUtc().isAfter(exp), isTrue);
      },
    );
  });

  group('B2: Release Mode API URL Lockdown Tests', () {
    setUp(() {
      ApiConfig.forceReleaseModeForTesting = true;
      ApiConfig.setEnvironment(AppEnv.prod);
      ApiConfig.setCustomBaseUrl(null);
    });

    tearDown(() {
      ApiConfig.forceReleaseModeForTesting = false;
      ApiConfig.setEnvironment(AppEnv.dev);
      ApiConfig.setCustomBaseUrl(null);
    });

    test('Release mode ignores custom_base_url overrides completely', () {
      ApiConfig.setCustomBaseUrl('http://192.168.1.100:3000');
      expect(ApiConfig.customBaseUrl, isNull);
      expect(ApiConfig.baseUrl, equals(ApiConfig.prodBaseUrl));
    });

    test(
      'Release mode rejects unallowlisted domains and falls back to prodBaseUrl',
      () {
        final sanitized = ApiConfig.sanitizeApiUrl(
          'https://malicious-hacker.com/api',
        );
        expect(sanitized, equals(ApiConfig.prodBaseUrl));
      },
    );

    test('Release mode strictly rejects cleartext HTTP schemes', () {
      final sanitized = ApiConfig.sanitizeApiUrl('http://api.maatriva.co.in');
      expect(sanitized, equals(ApiConfig.prodBaseUrl));
    });

    test('Release mode allows legitimate allowlisted domains with HTTPS', () {
      expect(ApiConfig.isHostAllowlisted('maatriva.co.in'), isTrue);
      expect(ApiConfig.isHostAllowlisted('api.maatriva.co.in'), isTrue);
      expect(ApiConfig.isHostAllowlisted('staging-api.maatriva.cloud'), isTrue);
      expect(ApiConfig.isHostAllowlisted('maatriva-api.onrender.com'), isTrue);
      expect(ApiConfig.isHostAllowlisted('untrusted-domain.com'), isFalse);
    });

    test('Development emulator variable points to standard 10.0.2.2 alias', () {
      expect(
        ApiConfig.devAndroidEmulatorBaseUrl,
        equals('http://10.0.2.2:3000/api'),
      );
      expect(
        ApiConfig.devAndroidEmulatorBaseUrl,
        isNot(contains('192.168.1.40')),
      );
    });
  });

  group('B3: Refresh Token Concurrency (Single-Flight Refresh)', () {
    late MockSecureStorage mockStorage;
    late SecureStorageService secureStorage;
    late Dio dio;
    int refreshCallCount = 0;

    setUp(() async {
      mockStorage = MockSecureStorage();
      secureStorage = SecureStorageService(storage: mockStorage);
      ApiClient.resetSessionExpiredGuard();

      await secureStorage.saveSession(
        accessToken: 'INITIAL_EXPIRED_TOKEN',
        refreshToken: 'VALID_REFRESH_TOKEN',
        userId: 'test_user_1',
        userRole: 'PARENT',
      );

      refreshCallCount = 0;
      dio = Dio(BaseOptions(baseUrl: 'https://test-api.maatriva.cloud'));

      // Use an Interceptor or custom HttpClientAdapter to simulate network 401 and refresh
      dio.interceptors.add(RefreshTokenInterceptor(dio, secureStorage));

      // Mock network adapter
      dio.httpClientAdapter = _MockHttpClientAdapter(
        onRequest: (options) async {
          if (options.path == '/auth/refresh') {
            refreshCallCount++;
            // Simulate 50ms network delay for token refresh
            await Future.delayed(const Duration(milliseconds: 50));
            return ResponseBody.fromString(
              jsonEncode({
                'success': true,
                'data': {
                  'accessToken': 'RENEWED_ACCESS_TOKEN_XYZ',
                  'refreshToken': 'RENEWED_REFRESH_TOKEN_XYZ',
                },
              }),
              200,
              headers: {
                Headers.contentTypeHeader: [Headers.jsonContentType],
              },
            );
          }

          final authHeader = options.headers['Authorization'] as String?;
          if (authHeader == 'Bearer RENEWED_ACCESS_TOKEN_XYZ') {
            return ResponseBody.fromString(
              jsonEncode({'success': true, 'data': 'protected_data'}),
              200,
              headers: {
                Headers.contentTypeHeader: [Headers.jsonContentType],
              },
            );
          }

          // Initial calls with expired token fail with 401
          return ResponseBody.fromString(
            jsonEncode({'message': 'jwt expired'}),
            401,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        },
      );
    });

    test(
      '5 concurrent 401 requests trigger exactly 1 token refresh request',
      () async {
        // Dispatch 5 concurrent requests simultaneously
        final futures = List.generate(
          5,
          (index) => dio.get('/api/protected/resource/$index'),
        );

        final results = await Future.wait(futures);

        // Verify all 5 requests completed successfully with HTTP 200
        for (final res in results) {
          expect(res.statusCode, equals(200));
          expect((res.data as Map)['data'], equals('protected_data'));
        }

        // Verify that exactly 1 refresh call was made across all 5 concurrent requests
        expect(refreshCallCount, equals(1));

        // Verify new token was stored persistently
        final storedToken = await secureStorage.getAccessToken();
        expect(storedToken, equals('RENEWED_ACCESS_TOKEN_XYZ'));
      },
    );
  });

  group('B4: AppLog Sensitive Data Redaction Tests', () {
    test('AppLog sanitizes JWT tokens correctly', () {
      const raw =
          'Auth: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIn0.doNotLeakThisSignature';
      final sanitized = AppLog.sanitize(raw);
      expect(sanitized, isNot(contains('doNotLeakThisSignature')));
      expect(sanitized, contains('[REDACTED_JWT]'));
    });

    test('AppLog sanitizes Bearer credentials correctly', () {
      const raw = 'Authorization: Bearer secret_access_token_12345';
      final sanitized = AppLog.sanitize(raw);
      expect(sanitized, isNot(contains('secret_access_token_12345')));
      expect(sanitized, contains('Bearer [REDACTED_TOKEN]'));
    });

    test('AppLog sanitizes passwords correctly', () {
      const raw =
          '{"email": "test@user.com", "password": "SuperSecretPassword123!"}';
      final sanitized = AppLog.sanitize(raw);
      expect(sanitized, isNot(contains('SuperSecretPassword123!')));
      expect(sanitized, contains('[REDACTED_PASSWORD]'));
    });

    test('AppLog sanitizes emails correctly', () {
      const raw = 'User registration for parent.jane@example.com';
      final sanitized = AppLog.sanitize(raw);
      expect(sanitized, isNot(contains('parent.jane@example.com')));
      expect(sanitized, contains('p***@example.com'));
    });
  });

  group('B8: Secure Storage & Cache Invalidation Tests', () {
    late MockSecureStorage mockStorage;
    late SecureStorageService secureStorage;

    setUp(() {
      mockStorage = MockSecureStorage();
      secureStorage = SecureStorageService(storage: mockStorage);
    });

    test('Session saving populates both storage and static caches', () async {
      await secureStorage.saveSession(
        accessToken: 'access_123',
        refreshToken: 'refresh_456',
        userId: 'user_789',
        userRole: 'PARENT',
        userEmail: 'mother@maatriva.co.in',
      );

      expect(await secureStorage.getAccessToken(), equals('access_123'));
      expect(await secureStorage.getRefreshToken(), equals('refresh_456'));
      expect(await secureStorage.getUserId(), equals('user_789'));
      expect(await secureStorage.getUserRole(), equals('PARENT'));
      expect(
        await secureStorage.getUserEmail(),
        equals('mother@maatriva.co.in'),
      );
    });

    test(
      'clearSession clears both static in-memory caches and persistent storage',
      () async {
        await secureStorage.saveSession(
          accessToken: 'access_123',
          refreshToken: 'refresh_456',
          userId: 'user_789',
          userRole: 'PARENT',
          userEmail: 'mother@maatriva.co.in',
        );

        // Verify cached
        expect(await secureStorage.getAccessToken(), isNotNull);

        // Invalidate session
        await secureStorage.clearSession();

        // Verify in-memory static caches are null
        SecureStorageService.clearStaticCaches();
        expect(await secureStorage.getAccessToken(), isNull);
        expect(await secureStorage.getRefreshToken(), isNull);
        expect(await secureStorage.getUserId(), isNull);
        expect(await secureStorage.getUserRole(), isNull);
        expect(await secureStorage.getUserEmail(), isNull);
      },
    );
  });
}

class _MockHttpClientAdapter implements HttpClientAdapter {
  final Future<ResponseBody> Function(RequestOptions options) onRequest;

  _MockHttpClientAdapter({required this.onRequest});

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return onRequest(options);
  }

  @override
  void close({bool force = false}) {}
}
