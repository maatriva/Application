import 'package:flutter/material.dart';
import '../../../../core/theme/clay_theme.dart';
import '../../../../shared/models/alert_payload.dart';

/// 4-tier mother-friendly alert severity ladder.
/// Never rely on color alone: each level provides a clear semantic label and distinctive icon.
enum AlertSeverityLevel {
  info,
  notice,
  urgent,
  emergency;

  static AlertSeverityLevel fromPayload(AlertPayload payload) {
    return fromString(payload.severity, type: payload.type);
  }

  static AlertSeverityLevel fromString(String severity, {String? type}) {
    // Offline cradle alerts are explicitly classified as URGENT tier
    if (type == 'device_offline' || type == 'offline') {
      return AlertSeverityLevel.urgent;
    }

    final s = severity.toLowerCase().trim();
    if (s == 'emergency' || s == 'critical' || s == 'danger_critical') {
      return AlertSeverityLevel.emergency;
    }
    if (s == 'urgent' || s == 'danger' || s == 'high') {
      return AlertSeverityLevel.urgent;
    }
    if (s == 'notice' || s == 'warning' || s == 'medium') {
      return AlertSeverityLevel.notice;
    }
    return AlertSeverityLevel.info;
  }

  Color color(ClayTheme clay) {
    switch (this) {
      case AlertSeverityLevel.info:
        return clay.secondary; // Soft lavender #B9A8F0
      case AlertSeverityLevel.notice:
        return clay.warning; // Amber #E89D42
      case AlertSeverityLevel.urgent:
        return clay.danger; // Coral #D95D5D
      case AlertSeverityLevel.emergency:
        return const Color(0xFFE53935); // Crimson Emergency
    }
  }

  IconData get icon {
    switch (this) {
      case AlertSeverityLevel.info:
        return Icons.info_outline_rounded;
      case AlertSeverityLevel.notice:
        return Icons.notifications_active_outlined;
      case AlertSeverityLevel.urgent:
        return Icons.warning_amber_rounded;
      case AlertSeverityLevel.emergency:
        return Icons.emergency_rounded;
    }
  }

  String get label {
    switch (this) {
      case AlertSeverityLevel.info:
        return 'INFO';
      case AlertSeverityLevel.notice:
        return 'NOTICE';
      case AlertSeverityLevel.urgent:
        return 'URGENT';
      case AlertSeverityLevel.emergency:
        return 'EMERGENCY';
    }
  }
}
