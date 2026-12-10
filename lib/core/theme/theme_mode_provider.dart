import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../storage/cache_service.dart';
import '../services/providers.dart';

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  final CacheService _cacheService;

  ThemeModeNotifier(this._cacheService)
    : super(_loadInitialMode(_cacheService));

  static ThemeMode _loadInitialMode(CacheService cache) {
    // Default to light (cream website palette) across all pages
    final cached = cache.getCachedThemeMode();
    if (cached == 'dark') {
      return ThemeMode.dark;
    }
    return ThemeMode.light;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await _cacheService.cacheThemeMode(mode.name);
  }

  Future<void> toggleLightDark() async {
    final newMode = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(newMode);
  }
}

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((
  ref,
) {
  final cache = ref.watch(cacheServiceProvider);
  return ThemeModeNotifier(cache);
});
