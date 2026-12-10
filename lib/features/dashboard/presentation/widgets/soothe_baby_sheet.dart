import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/clay_theme.dart';
import '../../../../shared/widgets/clay/clay.dart';
import '../../../music/providers/music_provider.dart';

class SootheBabySheet extends ConsumerStatefulWidget {
  final String babyName;

  const SootheBabySheet({super.key, required this.babyName});

  static Future<void> show(BuildContext context, {required String babyName}) {
    return ClaySheet.show(
      context: context,
      title: 'Soothe $babyName',
      builder: (_) => SootheBabySheet(babyName: babyName),
    );
  }

  @override
  ConsumerState<SootheBabySheet> createState() => _SootheBabySheetState();
}

class _SootheBabySheetState extends ConsumerState<SootheBabySheet> {
  int _rockingSpeedIndex = 1; // 0: Off, 1: Gentle, 2: Harmonic, 3: Deep
  final List<String> _rockingModes = [
    'Off',
    'Gentle Sway',
    'Harmonic',
    'Deep Soothe',
  ];

  @override
  Widget build(BuildContext context) {
    final clay = ClayTheme.of(context);
    final musicState = ref.watch(musicProvider);
    final musicNotifier = ref.read(musicProvider.notifier);

    final isPlaying = musicState.isPlaying;
    final currentTitle =
        musicState.currentSong?.title ?? 'Sweet Celestial Lullaby';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Gentle Cradle Illustration
          const Center(
            child: FloatingClay(
              distance: 5,
              duration: Duration(seconds: 4),
              child: ProceduralCradle(size: 110),
            ),
          ),
          const SizedBox(height: 18),

          // Cradle Rocking Speed Section
          Text(
            'Smart Cradle Rocking',
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: clay.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(_rockingModes.length, (index) {
                final isSelected = _rockingSpeedIndex == index;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ClayChip(
                    label: _rockingModes[index],
                    icon: index == 0
                        ? Icons.power_settings_new_rounded
                        : Icons.waves_rounded,
                    isSelected: isSelected,
                    onSelected: () {
                      setState(() => _rockingSpeedIndex = index);
                    },
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 24),

          // Soothing Lullaby Card
          ClayCard(
            elevation: 3,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    ClayIconBubble(
                      icon: Icons.music_note_rounded,
                      color: clay.primary,
                      size: 44,
                      iconSize: 22,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            currentTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: clay.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isPlaying
                                ? 'Now playing soothing melody'
                                : 'Paused',
                            style: TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 12,
                              color: clay.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        isPlaying
                            ? Icons.pause_circle_filled_rounded
                            : Icons.play_circle_fill_rounded,
                        color: clay.primary,
                        size: 38,
                      ),
                      onPressed: () {
                        musicNotifier.togglePlayPause();
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Volume slider
                Row(
                  children: [
                    Icon(
                      Icons.volume_down_rounded,
                      color: clay.textSecondary,
                      size: 20,
                    ),
                    Expanded(
                      child: ClaySlider(
                        value: musicState.volume,
                        min: 0.0,
                        max: 1.0,
                        onChanged: (val) {
                          musicNotifier.setVolume(val);
                        },
                      ),
                    ),
                    Icon(
                      Icons.volume_up_rounded,
                      color: clay.textSecondary,
                      size: 20,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          ClayButton(
            text: 'Save Soothing Settings',
            icon: Icons.check_rounded,
            variant: ClayButtonVariant.primary,
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
