import 'package:flutter/foundation.dart';

enum AppEnv { dev, staging, prod }

class ApiConfig {
  static AppEnv _environment = kReleaseMode ? AppEnv.prod : AppEnv.dev;

  static AppEnv get environment => _environment;
  static void setEnvironment(AppEnv env) {
    _environment = env;
  }

  /// Custom base URL override set dynamically at runtime (e.g. settings UI / diagnostics in debug mode)
  static String? _customBaseUrl;

  static String? get customBaseUrl => _customBaseUrl;

  /// Test harness override to simulate release mode validation
  static bool forceReleaseModeForTesting = false;

  static bool get _isRelease => kReleaseMode || forceReleaseModeForTesting;

  static void setCustomBaseUrl(String? url) {
    if (_isRelease) {
      // In release mode, custom base URL overrides are strictly forbidden and ignored
      _customBaseUrl = null;
      return;
    }

    if (url == null || url.trim().isEmpty) {
      _customBaseUrl = null;
    } else {
      _customBaseUrl = sanitizeApiUrl(url);
    }
  }

  /// Compile-time build configuration via --dart-define=API_BASE_URL=... (or --dart-define=API_URL=...)
  static const String _envApiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: String.fromEnvironment('API_URL'),
  );

  static const String devWebBaseUrl = 'http://localhost:3000/api';
  static const String devAndroidEmulatorBaseUrl = 'http://172.20.144.1:3000/api';
  static const String stagingBaseUrl = 'https://staging-api.maatriva.cloud/api';
  static const String prodBaseUrl = 'https://maatriva-api.onrender.com/api';

  /// Host allowlist for release builds
  static final Set<String> _allowlistedDomains = {
    'maatriva.co.in',
    'maatriva.cloud',
    Uri.parse(prodBaseUrl).host.toLowerCase(),
  };

  /// Returns true if the host is within an allowlisted domain or subdomain
  static bool isHostAllowlisted(String host) {
    final cleanHost = host.trim().toLowerCase().split(':')[0]; // strip port
    for (final domain in _allowlistedDomains) {
      if (cleanHost == domain || cleanHost.endsWith('.$domain')) {
        return true;
      }
    }
    return false;
  }

  /// Sanitizes and validates any API base URL string.
  /// In release mode:
  /// - Enforces HTTPS scheme only (rejects HTTP).
  /// - Validates host against the allowlist.
  /// - Strips trailing slashes and guarantees a single /api suffix.
  /// - Never auto-prefixes http://.
  static String sanitizeApiUrl(String input) {
    String formatted = input.trim();
    if (formatted.isEmpty) return _isRelease ? prodBaseUrl : '';

    if (_isRelease) {
      // In release mode, HTTP is strictly forbidden
      if (formatted.startsWith('http://')) {
        return prodBaseUrl;
      }

      if (!formatted.startsWith('https://')) {
        formatted = 'https://$formatted';
      }

      final uri = Uri.tryParse(formatted);
      if (uri == null || !uri.hasAuthority || !isHostAllowlisted(uri.host)) {
        return prodBaseUrl;
      }
    } else {
      // In debug mode, allow http:// and local development IPs / emulators
      if (!formatted.startsWith('http://') &&
          !formatted.startsWith('https://')) {
        formatted = 'http://$formatted';
      }
    }

    // Strip trailing slashes
    formatted = formatted.replaceAll(RegExp(r'/+$'), '');

    // Prevent double /api/api
    if (formatted.endsWith('/api/api')) {
      formatted = formatted.substring(0, formatted.length - 4);
    } else if (!formatted.endsWith('/api')) {
      formatted = '$formatted/api';
    }

    return formatted;
  }

  /// Returns true if the API Base URL is explicitly configured via runtime override or --dart-define.
  static bool get hasExplicitOverride =>
      (!_isRelease && _customBaseUrl != null && _customBaseUrl!.isNotEmpty) ||
      _envApiBaseUrl.isNotEmpty;

  /// Debug helper that logs the active Base URL and configuration source without credentials.
  static void logActiveBaseUrl() {
    if (kDebugMode) {
      final String source;
      if (!_isRelease && _customBaseUrl != null && _customBaseUrl!.isNotEmpty) {
        source = 'In-App Custom Setting';
      } else if (_envApiBaseUrl.isNotEmpty) {
        source = 'Compile-Time Environment (--dart-define)';
      } else {
        source = 'Default Environment (${_environment.name})';
      }
      debugPrint('[ApiConfig] Active API Base URL ($source): $baseUrl');
    }
  }

  /// Automatically selects the correct base URL based on platform and build mode.
  static String get baseUrl {
    if (_isRelease) {
      // Release mode: Ignore customBaseUrl completely
      if (_envApiBaseUrl.isNotEmpty) {
        final sanitizedEnv = sanitizeApiUrl(_envApiBaseUrl);
        if (sanitizedEnv.startsWith('https://')) {
          final uri = Uri.tryParse(sanitizedEnv);
          if (uri != null && isHostAllowlisted(uri.host)) {
            return sanitizedEnv;
          }
        }
      }

      switch (_environment) {
        case AppEnv.staging:
          return stagingBaseUrl;
        case AppEnv.prod:
        case AppEnv.dev:
          return prodBaseUrl;
      }
    }

    // Debug mode
    if (_customBaseUrl != null && _customBaseUrl!.isNotEmpty) {
      return sanitizeApiUrl(_customBaseUrl!);
    }
    if (_envApiBaseUrl.isNotEmpty) {
      return sanitizeApiUrl(_envApiBaseUrl);
    }

    switch (_environment) {
      case AppEnv.staging:
        return stagingBaseUrl;
      case AppEnv.prod:
        return prodBaseUrl;
      case AppEnv.dev:
        if (kIsWeb) {
          return devWebBaseUrl;
        }
        if (defaultTargetPlatform == TargetPlatform.android) {
          return devAndroidEmulatorBaseUrl;
        }
        return devWebBaseUrl;
    }
  }

  /// Automatically derives the WebSocket URL from the base HTTP URL.
  static String get wsBaseUrl {
    final httpUrl = baseUrl.replaceAll(RegExp(r'/api$'), '');
    if (httpUrl.startsWith('https://')) {
      return httpUrl.replaceFirst('https://', 'wss://');
    } else if (httpUrl.startsWith('http://')) {
      return httpUrl.replaceFirst('http://', 'ws://');
    }
    return _isRelease
        ? prodBaseUrl
              .replaceFirst('https://', 'wss://')
              .replaceAll(RegExp(r'/api$'), '')
        : 'ws://localhost:3000';
  }

  static const String apiVersion = 'v1';

  // 15-second timeouts
  static const int connectTimeout = 15000;
  static const int receiveTimeout = 15000;
  static const int sendTimeout = 15000;

  /// Resolves and sanitizes a media or server URL for the current client platform.
  static String resolveServerUrl(String? inputUrl) {
    if (inputUrl == null || inputUrl.trim().isEmpty) {
      return baseUrl;
    }

    String raw = inputUrl.trim();

    // Data URLs, Blob URLs, or explicit assets/ paths shouldn't be prepended with http://...
    if (raw.startsWith('data:') ||
        raw.startsWith('blob:') ||
        raw.startsWith('assets/')) {
      return raw;
    }

    final serverBase = baseUrl
        .replaceAll(RegExp(r'/+$'), '')
        .replaceAll(RegExp(r'/api$'), '');

    if (raw.startsWith('audio/')) {
      final filename = raw.substring(6);
      return '$serverBase/uploads/music/$filename';
    }

    if (raw.startsWith('http:///') || raw.startsWith('https:///')) {
      raw = raw.replaceFirst(RegExp(r'^https?:///'), '/');
    }

    // Relative paths (e.g. /uploads/music/file.mp3 or uploads/music/file.mp3)
    if (raw.startsWith('/') ||
        raw.startsWith('uploads/') ||
        raw.startsWith('api/')) {
      final cleanPath = raw.startsWith('/') ? raw : '/$raw';
      return '$serverBase$cleanPath';
    }

    // In release mode, external servers must be allowlisted HTTPS
    if (_isRelease) {
      final uri = Uri.tryParse(raw);
      if (uri != null && uri.scheme == 'https' && isHostAllowlisted(uri.host)) {
        return raw;
      }
      return baseUrl;
    }

    // Debug mode handling:
    String server = raw;
    if (!server.startsWith('http://') && !server.startsWith('https://')) {
      if (!server.contains('.')) {
        final cleanPath = server.startsWith('/') ? server : '/$server';
        final cleanBase = baseUrl.replaceAll(RegExp(r'/+$'), '');
        return '$cleanBase$cleanPath';
      }
      server = 'http://$server';
    }

    // Sanitize localhost / 127.0.0.1 / 10.0.2.2 for mobile & web
    final uri = Uri.tryParse(server);
    if (uri != null && uri.hasAuthority) {
      final host = uri.host.toLowerCase();
      if (host == 'localhost' || host == '127.0.0.1' || host == '10.0.2.2') {
        final currentBaseUri = Uri.tryParse(baseUrl);
        if (currentBaseUri != null && currentBaseUri.hasAuthority) {
          return uri
              .replace(
                scheme: currentBaseUri.scheme,
                host: currentBaseUri.host,
                port: currentBaseUri.port,
              )
              .toString();
        }
        return baseUrl;
      }
      return server;
    }

    if (server.contains('localhost') ||
        server.contains('127.0.0.1') ||
        server.contains('10.0.2.2')) {
      return baseUrl;
    }

    return server;
  }

  static bool isTesting = false;
}
