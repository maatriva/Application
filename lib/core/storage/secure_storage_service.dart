import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service managing secure storage for cryptographic keys and authentication tokens.
class SecureStorageService {
  final FlutterSecureStorage _storage;

  static String? _cachedAccessToken;
  static String? _cachedRefreshToken;
  static String? _cachedUserId;
  static String? _cachedUserRole;
  static String? _cachedUserEmail;

  static const AndroidOptions _defaultAndroidOptions = AndroidOptions(
    encryptedSharedPreferences: true,
  );

  static const IOSOptions _defaultIOSOptions = IOSOptions(
    accessibility: KeychainAccessibility.first_unlock_this_device,
  );

  static FlutterSecureStorage createDefaultStorage() {
    return const FlutterSecureStorage(
      aOptions: _defaultAndroidOptions,
      iOptions: _defaultIOSOptions,
    );
  }

  const SecureStorageService({
    this._storage = const FlutterSecureStorage(
      aOptions: _defaultAndroidOptions,
      iOptions: _defaultIOSOptions,
    ),
  });

  static const String _accessTokenKey = 'maatriva_access_token';
  static const String _refreshTokenKey = 'maatriva_refresh_token';
  static const String _userIdKey = 'maatriva_user_id';
  static const String _userRoleKey = 'maatriva_user_role';
  static const String _userEmailKey = 'maatriva_user_email';

  /// Save JWT tokens and session data.
  Future<void> saveSession({
    required String accessToken,
    required String refreshToken,
    required String userId,
    required String userRole,
    String? userEmail,
  }) async {
    _cachedAccessToken = accessToken;
    _cachedRefreshToken = refreshToken;
    _cachedUserId = userId;
    _cachedUserRole = userRole;
    if (userEmail != null) _cachedUserEmail = userEmail;

    try {
      await Future.wait([
        _storage.write(
          key: _accessTokenKey,
          value: accessToken,
          aOptions: _defaultAndroidOptions,
          iOptions: _defaultIOSOptions,
        ),
        _storage.write(
          key: _refreshTokenKey,
          value: refreshToken,
          aOptions: _defaultAndroidOptions,
          iOptions: _defaultIOSOptions,
        ),
        _storage.write(
          key: _userIdKey,
          value: userId,
          aOptions: _defaultAndroidOptions,
          iOptions: _defaultIOSOptions,
        ),
        _storage.write(
          key: _userRoleKey,
          value: userRole,
          aOptions: _defaultAndroidOptions,
          iOptions: _defaultIOSOptions,
        ),
        if (userEmail != null)
          _storage.write(
            key: _userEmailKey,
            value: userEmail,
            aOptions: _defaultAndroidOptions,
            iOptions: _defaultIOSOptions,
          ),
      ]);
    } catch (e) {
      debugPrint('[SecureStorage] Storage write error: $e');
    }

    // Mirror to SharedPreferences for Web reliability
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_accessTokenKey, accessToken);
      await prefs.setString(_refreshTokenKey, refreshToken);
      await prefs.setString(_userIdKey, userId);
      await prefs.setString(_userRoleKey, userRole);
      if (userEmail != null) {
        await prefs.setString(_userEmailKey, userEmail);
      }
    } catch (_) {}
  }

  /// Get the active access token.
  Future<String?> getAccessToken() async {
    if (_cachedAccessToken != null && _cachedAccessToken!.isNotEmpty) {
      return _cachedAccessToken;
    }
    String? token;
    try {
      token = await _storage.read(
        key: _accessTokenKey,
        aOptions: _defaultAndroidOptions,
        iOptions: _defaultIOSOptions,
      );
    } catch (e) {
      debugPrint('[SecureStorage] Error reading accessToken: $e');
    }

    if (token == null || token.isEmpty) {
      try {
        final prefs = await SharedPreferences.getInstance();
        token = prefs.getString(_accessTokenKey);
      } catch (_) {}
    }

    _cachedAccessToken = token;
    return token;
  }

  /// Get the active refresh token.
  Future<String?> getRefreshToken() async {
    if (_cachedRefreshToken != null && _cachedRefreshToken!.isNotEmpty) {
      return _cachedRefreshToken;
    }
    String? token;
    try {
      token = await _storage.read(
        key: _refreshTokenKey,
        aOptions: _defaultAndroidOptions,
        iOptions: _defaultIOSOptions,
      );
    } catch (e) {
      debugPrint('[SecureStorage] Error reading refreshToken: $e');
    }

    if (token == null || token.isEmpty) {
      try {
        final prefs = await SharedPreferences.getInstance();
        token = prefs.getString(_refreshTokenKey);
      } catch (_) {}
    }

    _cachedRefreshToken = token;
    return token;
  }

  /// Get the logged-in user's ID.
  Future<String?> getUserId() async {
    if (_cachedUserId != null && _cachedUserId!.isNotEmpty) {
      return _cachedUserId;
    }
    String? id;
    try {
      id = await _storage.read(
        key: _userIdKey,
        aOptions: _defaultAndroidOptions,
        iOptions: _defaultIOSOptions,
      );
    } catch (_) {}

    if (id == null || id.isEmpty) {
      try {
        final prefs = await SharedPreferences.getInstance();
        id = prefs.getString(_userIdKey);
      } catch (_) {}
    }

    _cachedUserId = id;
    return id;
  }

  /// Get the logged-in user's role.
  Future<String?> getUserRole() async {
    if (_cachedUserRole != null && _cachedUserRole!.isNotEmpty) {
      return _cachedUserRole;
    }
    String? role;
    try {
      role = await _storage.read(
        key: _userRoleKey,
        aOptions: _defaultAndroidOptions,
        iOptions: _defaultIOSOptions,
      );
    } catch (_) {}

    if (role == null || role.isEmpty) {
      try {
        final prefs = await SharedPreferences.getInstance();
        role = prefs.getString(_userRoleKey);
      } catch (_) {}
    }

    _cachedUserRole = role;
    return role;
  }

  /// Get the logged-in user's email.
  Future<String?> getUserEmail() async {
    if (_cachedUserEmail != null && _cachedUserEmail!.isNotEmpty) {
      return _cachedUserEmail;
    }
    String? email;
    try {
      email = await _storage.read(
        key: _userEmailKey,
        aOptions: _defaultAndroidOptions,
        iOptions: _defaultIOSOptions,
      );
    } catch (_) {}

    if (email == null || email.isEmpty) {
      try {
        final prefs = await SharedPreferences.getInstance();
        email = prefs.getString(_userEmailKey);
      } catch (_) {}
    }

    _cachedUserEmail = email;
    return email;
  }

  /// Clear all static in-memory caches.
  static void clearStaticCaches() {
    _cachedAccessToken = null;
    _cachedRefreshToken = null;
    _cachedUserId = null;
    _cachedUserRole = null;
    _cachedUserEmail = null;
  }

  /// Clears the token store on logout or session expiration.
  Future<void> clearSession() async {
    clearStaticCaches();

    try {
      await _storage.deleteAll(
        aOptions: _defaultAndroidOptions,
        iOptions: _defaultIOSOptions,
      );
    } catch (_) {
      try {
        await Future.wait([
          _storage.delete(
            key: _accessTokenKey,
            aOptions: _defaultAndroidOptions,
            iOptions: _defaultIOSOptions,
          ),
          _storage.delete(
            key: _refreshTokenKey,
            aOptions: _defaultAndroidOptions,
            iOptions: _defaultIOSOptions,
          ),
          _storage.delete(
            key: _userIdKey,
            aOptions: _defaultAndroidOptions,
            iOptions: _defaultIOSOptions,
          ),
          _storage.delete(
            key: _userRoleKey,
            aOptions: _defaultAndroidOptions,
            iOptions: _defaultIOSOptions,
          ),
          _storage.delete(
            key: _userEmailKey,
            aOptions: _defaultAndroidOptions,
            iOptions: _defaultIOSOptions,
          ),
        ]);
      } catch (_) {}
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_accessTokenKey);
      await prefs.remove(_refreshTokenKey);
      await prefs.remove(_userIdKey);
      await prefs.remove(_userRoleKey);
      await prefs.remove(_userEmailKey);
    } catch (_) {}
  }
}
