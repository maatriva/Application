import 'package:flutter/material.dart';

/// Central Design System Color Tokens for Maatriva.
///
/// ============================================================================
/// WEBSITE PALETTE MAPPING & BRAND EQUIVALENTS:
/// - Cream (#FFF6EE): Canvas / background / scaffold
/// - Blush (#FBE4DB): Alternate surface, chips, secondary containers
/// - Warm White (#FFFCF8): Primary card surfaces, modals, elevated surfaces
/// - Terracotta (#D9825F): Primary brand color, primary CTAs, active states
/// - Rose Clay (#F2B8A8): Soft accent, secondary buttons, subtle highlights
/// - Honey Gold (#F0C675): Celestial accent, stars, glowing moon, warm badges
/// - Deep Plum-Cocoa (#3A2F4B): Primary text, high-contrast button labels, icons
/// - Plum Dusk (#3B2A4A): Dark "Night Nursery" surfaces, nighttime cards
///
/// SAFETY & STATUS METRICS (Distinct from brand Terracotta):
/// - Soft Green (#2D724D / #8ED8B2): Normal / healthy state (with check icon)
/// - Warm Amber (#8C5500 / #F5C26B): Caution / elevated state (with alert icon)
/// - Coral-Red (#B83232 / #FF7E7E): Critical emergency state (with alert icon)
/// ============================================================================
class AppColors {
  AppColors._();

  // --- 1. CORE WEBSITE PALETTE TOKENS ---
  static const Color cream = Color(0xFFFFF6EE);
  static const Color blush = Color(0xFFFBE4DB);
  static const Color warmWhite = Color(0xFFFFFCF8);
  static const Color terracotta = Color(0xFFD9825F);
  static const Color terracottaDark = Color(0xFFC06E4D);
  static const Color terracottaSoft = Color(0xFFE29474);
  static const Color roseClay = Color(0xFFF2B8A8);
  static const Color roseClayDark = Color(0xFFD99080);
  static const Color honeyGold = Color(0xFFF0C675);
  static const Color honeyGoldDark = Color(0xFFD4A855);
  static const Color deepPlum = Color(0xFF3A2F4B);
  static const Color mutedPlum = Color(0xFF6A5A7B);
  static const Color subtlePlum = Color(0xFF8E7E9E);
  static const Color plumDusk = Color(0xFF3B2A4A);
  static const Color plumDuskDark = Color(0xFF2A1D36);
  static const Color plumDuskLight = Color(0xFF48345B);

  // High-Contrast Button & Interactive Label Tokens (WCAG AA Compliant)
  static const Color buttonTextLight = Color(0xFF261A32);
  static const Color buttonTextDark = Color(0xFF2A1D36);
  static const Color plumShadow = Color(0x1F3A2F4B);

  // --- 2. CANONICAL APP COLOR TOKENS ---
  static const Color background = cream;
  static const Color backgroundLight = warmWhite;
  static const Color cardBg = warmWhite;
  static const Color softTeal = blush; // Replaced cold teal with brand Blush
  static const Color divider = Color(0x1F3A2F4B); // Deep plum at 12% opacity

  // Brand Primaries & Accents
  static const Color primary = terracotta;
  static const Color primaryDark = terracottaDark;
  static const Color secondary = roseClay;
  static const Color primaryLight = blush;
  static const Color lavender = roseClay;

  // Typography
  static const Color textPrimary = deepPlum;
  static const Color textSecondary = mutedPlum;
  static const Color textTertiary = subtlePlum;
  static const Color textMuted = subtlePlum;

  // Semantic Health & Status (Strictly paired with icon & label)
  static const Color statusNormal = Color(0xFF2D724D); // Soft green (> 5.8:1)
  static const Color statusCaution = Color(0xFF8C5500); // Warm amber (> 6.7:1)
  static const Color statusCritical = Color(0xFFB83232); // Coral-red (> 6.7:1)
  static const Color statusNormalDark = Color(0xFF8ED8B2);
  static const Color statusCautionDark = Color(0xFFF5C26B);
  static const Color statusCriticalDark = Color(0xFFFF7E7E);

  // Status Chip & Healthcare Backgrounds
  static const Color sleepBg = blush;
  static const Color sleepText = statusNormal;

  static const Color healthBg = blush;
  static const Color healthText = terracotta;

  static const Color connectBg = blush;
  static const Color connectText = deepPlum;

  // Summary Metrics Circular Backgrounds & Icons
  static const Color tempBg = blush;
  static const Color tempIcon = terracotta;

  static const Color heartBg = blush;
  static const Color heartIcon = statusCritical;

  static const Color sleepProgressBg = blush;
  static const Color sleepProgressIcon = honeyGold;

  static const Color cryBg = blush;
  static const Color cryIcon = terracotta;

  // Live Camera Video Overlay Scrim
  static const Color cameraScrim = Color(0xB33B2A4A); // 70% Plum Dusk

  // --- 3. WARM PLUM-TINTED CLAY SHADOWS (No Cold Gray) ---
  static List<BoxShadow> softShadow = [
    BoxShadow(
      color: const Color(0xFF3A2F4B).withValues(alpha: 0.08),
      blurRadius: 18,
      spreadRadius: 0,
      offset: const Offset(0, 6),
    ),
    BoxShadow(
      color: const Color(0xFF3A2F4B).withValues(alpha: 0.03),
      blurRadius: 8,
      spreadRadius: 0,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> clayShadow = [
    BoxShadow(
      color: const Color(0xFFFFFCF8).withValues(alpha: 0.95),
      blurRadius: 12,
      spreadRadius: -2,
      offset: const Offset(-5, -5),
    ),
    BoxShadow(
      color: const Color(0xFF3A2F4B).withValues(alpha: 0.08),
      blurRadius: 18,
      spreadRadius: 0,
      offset: const Offset(5, 9),
    ),
  ];

  static List<BoxShadow> clayHeroShadow = [
    BoxShadow(
      color: const Color(0xFFFFFCF8).withValues(alpha: 0.9),
      blurRadius: 16,
      spreadRadius: -3,
      offset: const Offset(-6, -6),
    ),
    BoxShadow(
      color: const Color(0xFFD9825F).withValues(alpha: 0.18),
      blurRadius: 24,
      spreadRadius: 0,
      offset: const Offset(6, 12),
    ),
  ];

  static List<BoxShadow> predictiveClayShadow = [
    BoxShadow(
      color: const Color(0xFFFFFCF8).withValues(alpha: 0.9),
      blurRadius: 14,
      spreadRadius: -2,
      offset: const Offset(-4, -4),
    ),
    BoxShadow(
      color: const Color(0xFF3A2F4B).withValues(alpha: 0.07),
      blurRadius: 18,
      spreadRadius: 0,
      offset: const Offset(4, 8),
    ),
  ];

  // --- 4. LEGACY ALIASES (Cleanly remapped to website palette) ---
  static const Color aquaBg = cream;
  static const Color aquaSoft = blush;
  static const Color aquaMint = blush;
  static const Color royalBlue = terracotta;
  static const Color royalBlueLight = roseClay;
  static const Color periwinkle = roseClay;
  static const Color navyDeep = deepPlum;
  static const Color navyMedium = deepPlum;
  static const Color navyDark = deepPlum;
  static const Color lavenderAccent = roseClay;
  static const Color lavenderLight = blush;
  static const Color softMint = blush;
  static const Color softWarmAccent = blush;
  static const Color warmOrange = honeyGold;

  // Predictive Health Unified Design Tokens
  static const Color predictiveCardBg = warmWhite;
  static const Color predictiveCanvasBg = cream;

  // --- 5. WARM CELESTIAL BRAND GRADIENTS ---
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFD9825F), Color(0xFFC06E4D)],
  );

  static const LinearGradient heroCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFCF8), Color(0xFFFFF6EE), Color(0xFFFBE4DB)],
  );

  static const LinearGradient cradleCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFCF8), Color(0xFFFFF6EE), Color(0xFFFBE4DB)],
  );

  static const LinearGradient aiInsightGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFCF8), Color(0xFFFFF6EE), Color(0xFFFBE4DB)],
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFF6EE), Color(0xFFFBE4DB)],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFCF8), Color(0xFFFFF6EE)],
  );
}
