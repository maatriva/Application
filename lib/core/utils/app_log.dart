import 'package:flutter/foundation.dart';

/// Centralized application logging utility with sensitive data redaction.
/// In release mode, all logging is a complete no-op to prevent information leakage.
class AppLog {
  AppLog._();

  // Regular expressions to detect and redact sensitive authentication credentials & tokens
  static final RegExp _jwtRegex = RegExp(
    r'ey[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]+',
    caseSensitive: false,
  );

  static final RegExp _bearerRegex = RegExp(
    r'Bearer\s+[A-Za-z0-9_\-\.]+',
    caseSensitive: false,
  );

  static final RegExp _passwordRegex = RegExp(
    r'("?password"?\s*[:=]\s*)"([^"]+)"|("?password"?\s*[:=]\s*)'
    '([^'
    ']+)'
    '|("?password"?\s*[:=]\s*)([^\s,;&]+)',
    caseSensitive: false,
  );

  static final RegExp _emailRegex = RegExp(
    r'[a-zA-Z0-9_.+-]+@[a-zA-Z0-9-]+\.[a-zA-Z0-9-.]+',
    caseSensitive: false,
  );

  static final RegExp _tokenFieldRegex = RegExp(
    r'("?(?:refreshToken|accessToken|inviteToken|token|provisioningKey)"?\s*[:=]\s*)"([^"]+)"|("?(?:refreshToken|accessToken|inviteToken|token|provisioningKey)"?\s*[:=]\s*)'
    '([^'
    ']+)'
    '',
    caseSensitive: false,
  );

  /// Sanitizes sensitive values (JWT, tokens, passwords, emails) from log output.
  static String sanitize(String message) {
    if (message.isEmpty) return message;

    var sanitized = message;

    // 1. Redact JWTs
    sanitized = sanitized.replaceAll(_jwtRegex, '[REDACTED_JWT]');

    // 2. Redact Bearer headers
    sanitized = sanitized.replaceAll(_bearerRegex, 'Bearer [REDACTED_TOKEN]');

    // 3. Redact Password values
    sanitized = sanitized.replaceAllMapped(_passwordRegex, (match) {
      final prefix =
          match.group(1) ?? match.group(3) ?? match.group(5) ?? 'password: ';
      return '$prefix"[REDACTED_PASSWORD]"';
    });

    // 4. Redact Token fields in JSON or key-values
    sanitized = sanitized.replaceAllMapped(_tokenFieldRegex, (match) {
      final key = match.group(1) ?? match.group(3) ?? 'token: ';
      return '$key"[REDACTED_TOKEN]"';
    });

    // 5. Redact Emails (preserving initial character domain for debugging context)
    sanitized = sanitized.replaceAllMapped(_emailRegex, (match) {
      final email = match.group(0) ?? '';
      final atIndex = email.indexOf('@');
      if (atIndex > 1) {
        return '${email.substring(0, 1)}***@${email.substring(atIndex + 1)}';
      }
      return '[REDACTED_EMAIL]';
    });

    return sanitized;
  }

  /// Debug level log (only executes in debug mode)
  static void d(String message, {String tag = 'APP'}) {
    if (!kDebugMode) return;
    debugPrint('[$tag] ${sanitize(message)}');
  }

  /// Info level log (only executes in debug mode)
  static void i(String message, {String tag = 'APP'}) {
    if (!kDebugMode) return;
    debugPrint('[$tag] ℹ️ ${sanitize(message)}');
  }

  /// Warning level log (only executes in debug mode)
  static void w(String message, {String tag = 'APP'}) {
    if (!kDebugMode) return;
    debugPrint('[$tag] ⚠️ ${sanitize(message)}');
  }

  /// Error level log (only executes in debug mode)
  static void e(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    String tag = 'APP',
  }) {
    if (!kDebugMode) return;
    final sanitizedMsg = sanitize(message);
    if (error != null) {
      final sanitizedErr = sanitize(error.toString());
      debugPrint('[$tag] ❌ $sanitizedMsg: $sanitizedErr');
    } else {
      debugPrint('[$tag] ❌ $sanitizedMsg');
    }
    if (stackTrace != null) {
      debugPrint('[$tag] StackTrace: $stackTrace');
    }
  }
}
