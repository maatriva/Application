import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/clay_theme.dart';
import '../../../../core/theme/clay_typography.dart';
import '../../../../core/theme/theme_mode_provider.dart';
import '../../../../shared/clay/clay_card.dart';
import '../../../../shared/clay/clay_button.dart';
import '../../../../shared/clay/clay_badge.dart';
import '../../../../shared/clay/celestial_elements.dart';

/// Debug-only widget gallery demonstrating all components, tokens, typography scales,
/// accessibility pairings, and celestial nursery sculptures in both Dawn Clay and Moonlit Nursery themes.
class ClayGalleryScreen extends ConsumerStatefulWidget {
  const ClayGalleryScreen({super.key});

  @override
  ConsumerState<ClayGalleryScreen> createState() => _ClayGalleryScreenState();
}

class _ClayGalleryScreenState extends ConsumerState<ClayGalleryScreen> {
  double _textScale = 1.0;
  bool _isLoadingButton = false;
  int _cardTapCount = 0;

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final themeMode = ref.watch(themeModeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(_textScale),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Container(
          decoration: BoxDecoration(
            gradient: clay.backgroundGradient,
          ),
          child: SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  pinned: true,
                  backgroundColor: clay.surface.withValues(alpha: 0.92),
                  elevation: 0,
                  leading: IconButton(
                    icon: Icon(Icons.arrow_back, color: clay.textPrimary),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  title: Text(
                    'Celestial Clay Gallery',
                    style: ClayTypography.headlineMedium(color: clay.textPrimary),
                  ),
                  actions: [
                    IconButton(
                      tooltip: 'Toggle Theme',
                      icon: Icon(
                        isDark ? Icons.light_mode : Icons.dark_mode,
                        color: clay.moonGold,
                      ),
                      onPressed: () {
                        ref.read(themeModeProvider.notifier).toggleLightDark();
                      },
                    ),
                  ],
                ),
                SliverPadding(
                  padding: const EdgeInsets.all(ClayGeometry.space16),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // 1. Theme Mode Switcher
                      _buildThemeSelector(clay, themeMode),
                      const SizedBox(height: ClayGeometry.space24),

                      // 2. Celestial Nursery Sculpture Showcase
                      _buildCelestialSculpturesSection(clay, isDark),
                      const SizedBox(height: ClayGeometry.space24),

                      // 3. Typography & Text Scaling
                      _buildTypographySection(clay),
                      const SizedBox(height: ClayGeometry.space24),

                      // 4. Color Palette & WCAG Contrast Tokens
                      _buildColorTokensSection(clay, isDark),
                      const SizedBox(height: ClayGeometry.space24),

                      // 5. Geometry & Spacing Rules
                      _buildGeometrySection(clay),
                      const SizedBox(height: ClayGeometry.space24),

                      // 6. Clay Buttons
                      _buildButtonsSection(clay),
                      const SizedBox(height: ClayGeometry.space24),

                      // 7. Clay Badges & Status Chips
                      _buildBadgesSection(clay),
                      const SizedBox(height: ClayGeometry.space24),

                      // 8. Clay Cards & Interactive Containers
                      _buildCardsSection(clay),
                      const SizedBox(height: ClayGeometry.space24),

                      // 9. Modal Bottom Sheet (32dp)
                      _buildBottomSheetDemo(clay),
                      const SizedBox(height: ClayGeometry.space32),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildThemeSelector(ClayTheme clay, ThemeMode currentMode) {
    return ClayCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const ClayMoon(size: 32, showFace: false, showGlow: false),
              const SizedBox(width: ClayGeometry.space12),
              Expanded(
                child: Text(
                  'Theme Mode Selection',
                  style: ClayTypography.titleLarge(color: clay.textPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: ClayGeometry.space12),
          Text(
            'Switch dynamically between Dawn Clay (Light), Moonlit Nursery (Dark), and System default.',
            style: ClayTypography.bodyMedium(color: clay.textSecondary),
          ),
          const SizedBox(height: ClayGeometry.space16),
          Row(
            children: [
              Expanded(
                child: ClayButton(
                  height: 44,
                  label: 'Light',
                  variant: currentMode == ThemeMode.light
                      ? ClayButtonVariant.primary
                      : ClayButtonVariant.outline,
                  onPressed: () {
                    ref.read(themeModeProvider.notifier).setThemeMode(ThemeMode.light);
                  },
                ),
              ),
              const SizedBox(width: ClayGeometry.space8),
              Expanded(
                child: ClayButton(
                  height: 44,
                  label: 'Dark',
                  variant: currentMode == ThemeMode.dark
                      ? ClayButtonVariant.primary
                      : ClayButtonVariant.outline,
                  onPressed: () {
                    ref.read(themeModeProvider.notifier).setThemeMode(ThemeMode.dark);
                  },
                ),
              ),
              const SizedBox(width: ClayGeometry.space8),
              Expanded(
                child: ClayButton(
                  height: 44,
                  label: 'System',
                  variant: currentMode == ThemeMode.system
                      ? ClayButtonVariant.primary
                      : ClayButtonVariant.outline,
                  onPressed: () {
                    ref.read(themeModeProvider.notifier).setThemeMode(ThemeMode.system);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCelestialSculpturesSection(ClayTheme clay, bool isDark) {
    return ClayCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Celestial Nursery Sculptures',
            style: ClayTypography.titleLarge(color: clay.textPrimary),
          ),
          const SizedBox(height: ClayGeometry.space8),
          Text(
            'Hand-sculpted tactile nursery motifs with gentle contours, glows, and soft specular highlights.',
            style: ClayTypography.bodyMedium(color: clay.textSecondary),
          ),
          const SizedBox(height: ClayGeometry.space24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Column(
                children: [
                  const ClayMoon(size: 80, showGlow: true, showFace: true),
                  const SizedBox(height: ClayGeometry.space8),
                  Text('Clay Moon', style: ClayTypography.labelMedium(color: clay.textPrimary)),
                ],
              ),
              Column(
                children: [
                  const ClayCloud(width: 100, height: 60),
                  const SizedBox(height: ClayGeometry.space8),
                  Text('Clay Cloud', style: ClayTypography.labelMedium(color: clay.textPrimary)),
                ],
              ),
              Column(
                children: [
                  const ClayStar(size: 40, showGlow: true),
                  const SizedBox(height: ClayGeometry.space8),
                  Text('Clay Star', style: ClayTypography.labelMedium(color: clay.textPrimary)),
                ],
              ),
              Column(
                children: [
                  const ClayPlanet(size: 48),
                  const SizedBox(height: ClayGeometry.space8),
                  Text('Clay Planet', style: ClayTypography.labelMedium(color: clay.textPrimary)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTypographySection(ClayTheme clay) {
    return ClayCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Typography & Scaling',
                style: ClayTypography.titleLarge(color: clay.textPrimary),
              ),
              ClayBadge(
                label: 'Scale: ${_textScale.toStringAsFixed(1)}x',
                variant: ClayBadgeVariant.celestial,
              ),
            ],
          ),
          const SizedBox(height: ClayGeometry.space8),
          Text(
            'Headings set in Fredoka. Body copy set in Nunito (minimum 16sp). Supports up to 1.3x scale without overflow.',
            style: ClayTypography.bodyMedium(color: clay.textSecondary),
          ),
          const SizedBox(height: ClayGeometry.space12),
          Slider(
            value: _textScale,
            min: 1.0,
            max: 1.3,
            divisions: 3,
            label: '${_textScale.toStringAsFixed(1)}x',
            activeColor: clay.primary,
            onChanged: (val) => setState(() => _textScale = val),
          ),
          const Divider(height: 24),
          Text('displayLarge (32sp)', style: ClayTypography.displayLarge(color: clay.textPrimary)),
          const SizedBox(height: ClayGeometry.space4),
          Text('displayMedium (28sp)', style: ClayTypography.displayMedium(color: clay.textPrimary)),
          const SizedBox(height: ClayGeometry.space4),
          Text('headlineLarge (24sp)', style: ClayTypography.headlineLarge(color: clay.textPrimary)),
          const SizedBox(height: ClayGeometry.space4),
          Text('headlineMedium (20sp)', style: ClayTypography.headlineMedium(color: clay.textPrimary)),
          const SizedBox(height: ClayGeometry.space4),
          Text('titleLarge (18sp)', style: ClayTypography.titleLarge(color: clay.textPrimary)),
          const SizedBox(height: ClayGeometry.space8),
          Text('bodyLarge (17sp) - Baby Arya is sleeping soundly.', style: ClayTypography.bodyLarge(color: clay.textPrimary)),
          const SizedBox(height: ClayGeometry.space4),
          Text('bodyMedium (16sp) - Room temperature 22.5°C, humidity 48%.', style: ClayTypography.bodyMedium(color: clay.textSecondary)),
          const SizedBox(height: ClayGeometry.space4),
          Text('bodySmall (16sp) - Last synchronized 2 minutes ago.', style: ClayTypography.bodySmall(color: clay.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildColorTokensSection(ClayTheme clay, bool isDark) {
    return ClayCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'WCAG 2.1 AA Color & Contrast Tokens',
            style: ClayTypography.titleLarge(color: clay.textPrimary),
          ),
          const SizedBox(height: ClayGeometry.space8),
          Text(
            'All text and surface combinations guarantee >= 4.5:1 for standard text and >= 3.0:1 for large elements.',
            style: ClayTypography.bodyMedium(color: clay.textSecondary),
          ),
          const SizedBox(height: ClayGeometry.space16),
          Wrap(
            spacing: ClayGeometry.space8,
            runSpacing: ClayGeometry.space8,
            children: [
              _buildColorSwatch('Primary', clay.primary, isDark ? '10.2:1' : '6.1:1', true),
              _buildColorSwatch('Secondary', clay.secondary, 'AA Pass', true),
              _buildColorSwatch('Moon Gold', clay.moonGold, 'AA Pass', true),
              _buildColorSwatch('Success', clay.textSuccess, '5.2:1', true),
              _buildColorSwatch('Warning', clay.textWarning, '5.4:1', true),
              _buildColorSwatch('Danger', clay.textDanger, '4.8:1', true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildColorSwatch(String name, Color color, String ratio, bool passes) {
    return Container(
      width: 105,
      padding: const EdgeInsets.all(ClayGeometry.space8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.35),
            offset: const Offset(1, 3),
            blurRadius: 6,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Color(0xFF14112B),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            ratio,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2E2A5C),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGeometrySection(ClayTheme clay) {
    return ClayCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Geometry & Accessibility Specs',
            style: ClayTypography.titleLarge(color: clay.textPrimary),
          ),
          const SizedBox(height: ClayGeometry.space12),
          _buildSpecRow('Card Radius', '28 dp', clay),
          _buildSpecRow('Button Radius', '24 dp', clay),
          _buildSpecRow('Chip / Badge Radius', '999 dp (Stadium)', clay),
          _buildSpecRow('Bottom Sheet Top Radius', '32 dp', clay),
          _buildSpecRow('Min Touch Target', '>= 48 x 48 dp', clay),
          _buildSpecRow('Spacing Scale', '4, 8, 12, 16, 24, 32 dp', clay),
          _buildSpecRow('Body Font Minimum', '16 sp (WCAG AA)', clay),
        ],
      ),
    );
  }

  Widget _buildSpecRow(String label, String value, ClayTheme clay) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: ClayTypography.bodyMedium(color: clay.textSecondary)),
          ClayBadge(label: value, variant: ClayBadgeVariant.neutral),
        ],
      ),
    );
  }

  Widget _buildButtonsSection(ClayTheme clay) {
    return ClayCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Clay Buttons',
                style: ClayTypography.titleLarge(color: clay.textPrimary),
              ),
              ClayButton(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                label: _isLoadingButton ? 'Stop' : 'Toggle Load',
                variant: ClayButtonVariant.outline,
                onPressed: () => setState(() => _isLoadingButton = !_isLoadingButton),
              ),
            ],
          ),
          const SizedBox(height: ClayGeometry.space16),
          ClayButton(
            width: double.infinity,
            label: 'Primary Button',
            icon: const Icon(Icons.favorite, size: 20),
            isLoading: _isLoadingButton,
            onPressed: () {},
          ),
          const SizedBox(height: ClayGeometry.space12),
          Row(
            children: [
              Expanded(
                child: ClayButton(
                  label: 'Secondary',
                  variant: ClayButtonVariant.secondary,
                  onPressed: () {},
                ),
              ),
              const SizedBox(width: ClayGeometry.space12),
              Expanded(
                child: ClayButton(
                  label: 'Outline',
                  variant: ClayButtonVariant.outline,
                  onPressed: () {},
                ),
              ),
            ],
          ),
          const SizedBox(height: ClayGeometry.space12),
          Row(
            children: [
              Expanded(
                child: ClayButton(
                  label: 'Danger Action',
                  variant: ClayButtonVariant.danger,
                  onPressed: () {},
                ),
              ),
              const SizedBox(width: ClayGeometry.space12),
              const Expanded(
                child: ClayButton(
                  label: 'Disabled',
                  onPressed: null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBadgesSection(ClayTheme clay) {
    return ClayCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Clay Badges & Status Chips',
            style: ClayTypography.titleLarge(color: clay.textPrimary),
          ),
          const SizedBox(height: ClayGeometry.space16),
          Wrap(
            spacing: ClayGeometry.space8,
            runSpacing: ClayGeometry.space8,
            children: [
              ClayBadge(
                label: 'Cradle Connected',
                icon: Icon(Icons.check_circle_outline, size: 16, color: clay.textSuccess),
                variant: ClayBadgeVariant.success,
              ),
              ClayBadge(
                label: 'High Humidity',
                icon: Icon(Icons.warning_amber_rounded, size: 16, color: clay.textWarning),
                variant: ClayBadgeVariant.warning,
              ),
              ClayBadge(
                label: 'Cry Detected',
                icon: Icon(Icons.error_outline, size: 16, color: clay.textDanger),
                variant: ClayBadgeVariant.danger,
              ),
              const ClayBadge(
                label: 'Moonlit Mode',
                icon: Icon(Icons.nightlight_round, size: 16),
                variant: ClayBadgeVariant.celestial,
              ),
              const ClayBadge(
                label: 'Offline Cache',
                variant: ClayBadgeVariant.neutral,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCardsSection(ClayTheme clay) {
    return Column(
      children: [
        ClayCard(
          onTap: () => setState(() => _cardTapCount++),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Interactive Clay Card (Tap me)',
                    style: ClayTypography.titleLarge(color: clay.textPrimary),
                  ),
                  const ClayStar(size: 20),
                ],
              ),
              const SizedBox(height: ClayGeometry.space8),
              Text(
                'Features tactile press elevation damping and soft bounce on release. Tap count: $_cardTapCount',
                style: ClayTypography.bodyMedium(color: clay.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomSheetDemo(ClayTheme clay) {
    return ClayButton(
      width: double.infinity,
      label: 'Open Clay Bottom Sheet (32dp)',
      icon: const Icon(Icons.keyboard_arrow_up, size: 20),
      onPressed: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: clay.surface,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(ClayGeometry.sheetRadius),
            ),
          ),
          builder: (sheetContext) {
            return Padding(
              padding: const EdgeInsets.all(ClayGeometry.space24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: clay.textSecondary.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(height: ClayGeometry.space16),
                  const ClayMoon(size: 48, showFace: true),
                  const SizedBox(height: ClayGeometry.space12),
                  Text(
                    'Pillowy Bottom Sheet',
                    style: ClayTypography.headlineMedium(color: clay.textPrimary),
                  ),
                  const SizedBox(height: ClayGeometry.space8),
                  Text(
                    'Crafted with top radius 32dp and generous touch targets.',
                    style: ClayTypography.bodyMedium(color: clay.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: ClayGeometry.space24),
                  ClayButton(
                    width: double.infinity,
                    label: 'Close Sheet',
                    onPressed: () => Navigator.of(sheetContext).pop(),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
