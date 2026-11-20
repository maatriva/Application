import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/clay_theme.dart';
import '../../../../core/theme/clay_typography.dart';
import '../../../../core/theme/theme_mode_provider.dart';
import '../../../../core/theme/motion_provider.dart';
import '../../../../shared/widgets/clay/clay.dart';
import '../../../../shared/models/baby_profile.dart';
import '../../../../features/dashboard/presentation/widgets/baby_status_hero_card.dart';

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
  bool _demoToggleValue = true;
  double _demoSliderValue = 0.65;
  int _selectedChipIndex = 0;
  int _bottomNavIndex = 0;
  final TextEditingController _textController = TextEditingController(
    text: 'Baby Arya',
  );

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final themeMode = ref.watch(themeModeProvider);
    final reduceMotion = ref.watch(reduceMotionProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(_textScale)),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: CelestialBackground(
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
                    style: ClayTypography.headlineMedium(
                      color: clay.textPrimary,
                    ),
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
                      // 1. Theme & Accessibility Settings
                      _buildThemeAndMotionSettings(
                        clay,
                        themeMode,
                        reduceMotion,
                      ),
                      const SizedBox(height: ClayGeometry.space24),

                      // 2. Baby Moon Hero Card (3D Tilt)
                      _buildHeroCardSection(clay),
                      const SizedBox(height: ClayGeometry.space24),

                      // 3. Floating Clay & Celestial Sculptures
                      _buildFloatingClaySection(clay),
                      const SizedBox(height: ClayGeometry.space24),

                      // 4. Procedural Nursery Illustrations
                      _buildProceduralIllustrationsSection(clay),
                      const SizedBox(height: ClayGeometry.space24),

                      // 5. Typography & Text Scaling
                      _buildTypographySection(clay),
                      const SizedBox(height: ClayGeometry.space24),

                      // 6. Clay Buttons
                      _buildButtonsSection(clay),
                      const SizedBox(height: ClayGeometry.space24),

                      // 7. Interactive Toggles, Sliders & Progress Rings
                      _buildControlsSection(clay),
                      const SizedBox(height: ClayGeometry.space24),

                      // 8. Clay Chips & Icon Bubbles
                      _buildChipsAndBubblesSection(clay),
                      const SizedBox(height: ClayGeometry.space24),

                      // 9. Clay Text Field
                      _buildTextFieldSection(clay),
                      const SizedBox(height: ClayGeometry.space24),

                      // 10. Clay Skeleton Loaders
                      _buildSkeletonSection(clay),
                      const SizedBox(height: ClayGeometry.space24),

                      // 11. Milestone Celebrations
                      _buildMilestoneSection(clay),
                      const SizedBox(height: ClayGeometry.space24),

                      // 12. Clay Bottom Sheet (32dp)
                      _buildBottomSheetDemo(clay),
                      const SizedBox(height: ClayGeometry.space24),

                      // 13. Clay Bottom Nav Bar
                      _buildBottomNavSection(clay),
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

  Widget _buildThemeAndMotionSettings(
    ClayTheme clay,
    ThemeMode currentMode,
    bool reduceMotion,
  ) {
    return ClayCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const ClayIconBubble(
                icon: Icon(Icons.palette_outlined, size: 22),
              ),
              const SizedBox(width: ClayGeometry.space12),
              Expanded(
                child: Text(
                  'Theme & Motion Settings',
                  style: ClayTypography.titleLarge(color: clay.textPrimary),
                ),
              ),
            ],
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
                      : ClayButtonVariant.ghost,
                  onPressed: () {
                    ref
                        .read(themeModeProvider.notifier)
                        .setThemeMode(ThemeMode.light);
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
                      : ClayButtonVariant.ghost,
                  onPressed: () {
                    ref
                        .read(themeModeProvider.notifier)
                        .setThemeMode(ThemeMode.dark);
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
                      : ClayButtonVariant.ghost,
                  onPressed: () {
                    ref
                        .read(themeModeProvider.notifier)
                        .setThemeMode(ThemeMode.system);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: ClayGeometry.space16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Reduce Motion (Accessibility)',
                      style: ClayTypography.titleMedium(
                        color: clay.textPrimary,
                      ),
                    ),
                    Text(
                      'Suppresses float, pulse, and particle motion',
                      style: ClayTypography.bodySmall(
                        color: clay.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: ClayGeometry.space12),
              ClayToggle(
                value: reduceMotion,
                onChanged: (val) {
                  ref.read(reduceMotionProvider.notifier).setReduceMotion(val);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCardSection(ClayTheme clay) {
    final sampleBaby = BabyProfile(
      id: 'baby-sample',
      parentId: 'parent-demo',
      name: 'Arya',
      birthDate: DateTime.now().subtract(const Duration(days: 120)),
      gender: 'female',
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            'Baby Moon Hero (Drag for 3D Tilt)',
            style: ClayTypography.titleLarge(color: clay.textPrimary),
          ),
        ),
        BabyStatusHeroCard(baby: sampleBaby, onTap: () {}),
      ],
    );
  }

  Widget _buildFloatingClaySection(ClayTheme clay) {
    return ClayCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Floating Clay (Idle Sine Bobbing & Oscillation)',
            style: ClayTypography.titleLarge(color: clay.textPrimary),
          ),
          const SizedBox(height: ClayGeometry.space8),
          Text(
            'Gentle 4–6s sine bob with rotational movement. Pauses on background and disables in Reduce Motion.',
            style: ClayTypography.bodyMedium(color: clay.textSecondary),
          ),
          const SizedBox(height: ClayGeometry.space24),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              FloatingClay(
                duration: Duration(seconds: 4),
                child: ClayMoon(size: 64, showFace: true),
              ),
              FloatingClay(
                duration: Duration(seconds: 5),
                verticalDistance: 6,
                child: ClayPlanet(size: 48),
              ),
              FloatingClay(
                duration: Duration(seconds: 6),
                child: ClayLunaMascotIllustration(size: 64),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProceduralIllustrationsSection(ClayTheme clay) {
    return ClayCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Procedural Nursery Illustrations',
            style: ClayTypography.titleLarge(color: clay.textPrimary),
          ),
          const SizedBox(height: ClayGeometry.space8),
          Text(
            'GPU-rendered CustomPainters (0 asset MB). Vector sharp at all resolutions.',
            style: ClayTypography.bodyMedium(color: clay.textSecondary),
          ),
          const SizedBox(height: ClayGeometry.space16),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              ClayCradleIllustration(size: 56),
              ClayBottleIllustration(size: 56),
              ClayHeartIllustration(size: 52),
              ClayMusicNoteIllustration(size: 52),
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
              ClayChip(
                label: '${_textScale.toStringAsFixed(1)}x',
                isSelected: true,
              ),
            ],
          ),
          const SizedBox(height: ClayGeometry.space8),
          Text(
            'Headings set in Fredoka. Body copy set in Nunito (minimum 16sp).',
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
          Text(
            'displayLarge (32sp)',
            style: ClayTypography.displayLarge(color: clay.textPrimary),
          ),
          const SizedBox(height: ClayGeometry.space4),
          Text(
            'headlineMedium (20sp)',
            style: ClayTypography.headlineMedium(color: clay.textPrimary),
          ),
          const SizedBox(height: ClayGeometry.space4),
          Text(
            'bodyLarge (17sp) - Baby is safe.',
            style: ClayTypography.bodyLarge(color: clay.textPrimary),
          ),
          const SizedBox(height: ClayGeometry.space4),
          Text(
            'bodyMedium (16sp) - Room temp 22°C.',
            style: ClayTypography.bodyMedium(color: clay.textSecondary),
          ),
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
                variant: ClayButtonVariant.ghost,
                onPressed: () =>
                    setState(() => _isLoadingButton = !_isLoadingButton),
              ),
            ],
          ),
          const SizedBox(height: ClayGeometry.space16),
          ClayButton(
            width: double.infinity,
            label: 'Primary Button',
            icon: const Icon(Icons.favorite_rounded, size: 20),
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
                  label: 'Danger',
                  variant: ClayButtonVariant.danger,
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
                  label: 'Ghost Button',
                  variant: ClayButtonVariant.ghost,
                  onPressed: () {},
                ),
              ),
              const SizedBox(width: ClayGeometry.space12),
              const Expanded(
                child: ClayButton(label: 'Disabled', onPressed: null),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildControlsSection(ClayTheme clay) {
    return ClayCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Clay Controls (Toggle, Slider, Ring)',
            style: ClayTypography.titleLarge(color: clay.textPrimary),
          ),
          const SizedBox(height: ClayGeometry.space16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Smart Cradle Auto-Soothe',
                style: ClayTypography.bodyMedium(color: clay.textPrimary),
              ),
              ClayToggle(
                value: _demoToggleValue,
                onChanged: (val) => setState(() => _demoToggleValue = val),
              ),
            ],
          ),
          const SizedBox(height: ClayGeometry.space16),
          Text(
            'White Noise Volume: ${(_demoSliderValue * 100).toInt()}%',
            style: ClayTypography.bodyMedium(color: clay.textPrimary),
          ),
          const SizedBox(height: ClayGeometry.space8),
          ClaySlider(
            value: _demoSliderValue,
            onChanged: (val) => setState(() => _demoSliderValue = val),
          ),
          const SizedBox(height: ClayGeometry.space16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              ClayProgressRing(
                value: 0.82,
                size: 72,
                child: Text(
                  '82%',
                  style: ClayTypography.labelMedium(color: clay.textPrimary),
                ),
              ),
              ClayProgressRing(
                value: 0.54,
                size: 72,
                child: Text(
                  '54%',
                  style: ClayTypography.labelMedium(color: clay.textPrimary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChipsAndBubblesSection(ClayTheme clay) {
    return ClayCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Clay Chips & Icon Bubbles',
            style: ClayTypography.titleLarge(color: clay.textPrimary),
          ),
          const SizedBox(height: ClayGeometry.space16),
          Wrap(
            spacing: ClayGeometry.space8,
            runSpacing: ClayGeometry.space8,
            children: [
              ClayChip(
                label: 'All Vitals',
                icon: const Icon(Icons.child_care_rounded, size: 16),
                isSelected: _selectedChipIndex == 0,
                onSelected: (_) => setState(() => _selectedChipIndex = 0),
              ),
              ClayChip(
                label: 'Heart Rate',
                icon: const Icon(Icons.favorite_rounded, size: 16),
                isSelected: _selectedChipIndex == 1,
                onSelected: (_) => setState(() => _selectedChipIndex = 1),
              ),
              ClayChip(
                label: 'Sleep Stage',
                icon: const Icon(Icons.nightlight_round, size: 16),
                isSelected: _selectedChipIndex == 2,
                onSelected: (_) => setState(() => _selectedChipIndex = 2),
              ),
            ],
          ),
          const SizedBox(height: ClayGeometry.space16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              ClayIconBubble(
                icon: Icon(Icons.videocam_rounded, color: clay.textPrimary),
                onTap: () {},
                tooltip: 'Live Video',
              ),
              ClayIconBubble(
                icon: Icon(Icons.mic_rounded, color: clay.textPrimary),
                onTap: () {},
                tooltip: 'Talk to Baby',
              ),
              ClayIconBubble(
                icon: Icon(Icons.music_note_rounded, color: clay.textPrimary),
                hasGlow: true,
                onTap: () {},
                tooltip: 'Lullaby Player',
              ),
              ClayIconBubble(
                icon: Icon(Icons.bedtime_rounded, color: clay.textPrimary),
                onTap: () {},
                tooltip: 'Night Light',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTextFieldSection(ClayTheme clay) {
    return ClayCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Clay Text Field',
            style: ClayTypography.titleLarge(color: clay.textPrimary),
          ),
          const SizedBox(height: ClayGeometry.space16),
          ClayTextField(
            controller: _textController,
            label: 'Baby Name',
            hintText: 'Enter name',
            prefixIcon: Icon(Icons.face_rounded, color: clay.primary),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonSection(ClayTheme clay) {
    return ClayCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Clay Skeletons (Blob Loaders)',
            style: ClayTypography.titleLarge(color: clay.textPrimary),
          ),
          const SizedBox(height: ClayGeometry.space16),
          const Row(
            children: [
              ClaySkeleton.circle(size: 48),
              SizedBox(width: ClayGeometry.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClaySkeleton.line(height: 14),
                    SizedBox(height: 6),
                    ClaySkeleton.line(width: 140, height: 12),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMilestoneSection(ClayTheme clay) {
    return ClayCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Milestone Confetti Micro-interaction',
            style: ClayTypography.titleLarge(color: clay.textPrimary),
          ),
          const SizedBox(height: ClayGeometry.space12),
          Row(
            children: [
              Expanded(
                child: ClayButton(
                  height: 42,
                  label: 'Pairing 🎉',
                  onPressed: () => StarBurstConfetti.show(
                    context: context,
                    milestone: MilestoneType.firstPairing,
                  ),
                ),
              ),
              const SizedBox(width: ClayGeometry.space8),
              Expanded(
                child: ClayButton(
                  height: 42,
                  label: '7-Night 🌟',
                  variant: ClayButtonVariant.secondary,
                  onPressed: () => StarBurstConfetti.show(
                    context: context,
                    milestone: MilestoneType.sevenNightStreak,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomSheetDemo(ClayTheme clay) {
    return ClayButton(
      width: double.infinity,
      label: 'Open Clay Sheet (32dp)',
      icon: const Icon(Icons.keyboard_arrow_up_rounded, size: 20),
      onPressed: () {
        ClaySheet.show(
          context: context,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ClayMoon(size: 56, showFace: true),
              const SizedBox(height: ClayGeometry.space12),
              Text(
                'Pillowy Clay Sheet',
                style: ClayTypography.headlineMedium(color: clay.textPrimary),
              ),
              const SizedBox(height: ClayGeometry.space8),
              Text(
                'Crafted with 32dp top radius and clay surface styling.',
                style: ClayTypography.bodyMedium(color: clay.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: ClayGeometry.space24),
              ClayButton(
                width: double.infinity,
                label: 'Close Sheet',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBottomNavSection(ClayTheme clay) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            'Clay Bottom Nav Bar',
            style: ClayTypography.titleLarge(color: clay.textPrimary),
          ),
        ),
        ClayBottomNav(
          currentIndex: _bottomNavIndex,
          onTap: (i) => setState(() => _bottomNavIndex = i),
          items: const [
            ClayBottomNavItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Nursery',
            ),
            ClayBottomNavItem(
              icon: Icon(Icons.bar_chart_outlined),
              activeIcon: Icon(Icons.bar_chart_rounded),
              label: 'Reports',
            ),
            ClayBottomNavItem(
              icon: Icon(Icons.music_note_outlined),
              activeIcon: Icon(Icons.music_note_rounded),
              label: 'Lullabies',
            ),
            ClayBottomNavItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ],
    );
  }
}
