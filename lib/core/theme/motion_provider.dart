import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../storage/cache_service.dart';
import '../services/providers.dart';

class ReduceMotionNotifier extends StateNotifier<bool> {
  final CacheService _cacheService;

  ReduceMotionNotifier(this._cacheService)
    : super(_cacheService.getCachedReduceMotion() ?? false);

  Future<void> setReduceMotion(bool enabled) async {
    state = enabled;
    await _cacheService.cacheReduceMotion(enabled);
  }

  Future<void> toggle() async {
    await setReduceMotion(!state);
  }
}

final reduceMotionProvider = StateNotifierProvider<ReduceMotionNotifier, bool>((
  ref,
) {
  final cache = ref.watch(cacheServiceProvider);
  return ReduceMotionNotifier(cache);
});

/// Helper utility to determine whether animations should be suppressed
/// based on system accessibility settings (MediaQuery.disableAnimations)
/// or user preference.
class MotionUtils {
  MotionUtils._();

  static bool shouldReduceMotion(
    BuildContext context, [
    bool? userReduceMotion,
  ]) {
    final systemDisabled =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return systemDisabled || (userReduceMotion ?? false);
  }
}
