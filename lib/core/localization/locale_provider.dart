import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/providers.dart';
import '../../l10n/generated/app_localizations.dart';

export '../../l10n/generated/app_localizations.dart';

/// Extension on BuildContext for quick type-safe localized strings access.
extension LocalizedBuildContext on BuildContext {
  AppLocalizations get l10n {
    final localizations = AppLocalizations.of(this);
    if (localizations == null) {
      throw FlutterError(
        'AppLocalizations not found in context. Ensure MaterialApp includes AppLocalizations.delegate.',
      );
    }
    return localizations;
  }
}

class LocaleNotifier extends StateNotifier<Locale> {
  final Ref _ref;

  LocaleNotifier(this._ref) : super(const Locale('en')) {
    _loadInitialLocale();
  }

  void _loadInitialLocale() {
    try {
      final cacheService = _ref.read(cacheServiceProvider);
      final cachedCode = cacheService.getCachedLocaleCode();
      if (cachedCode != null && (cachedCode == 'hi' || cachedCode == 'en')) {
        state = Locale(cachedCode);
      }
    } catch (_) {
      // Keep default 'en'
    }
  }

  Future<void> setLocale(Locale newLocale) async {
    if (state == newLocale) return;
    state = newLocale;
    try {
      final cacheService = _ref.read(cacheServiceProvider);
      await cacheService.cacheLocaleCode(newLocale.languageCode);
    } catch (_) {}
  }

  Future<void> toggleLanguage() async {
    final next = state.languageCode == 'en'
        ? const Locale('hi')
        : const Locale('en');
    await setLocale(next);
  }
}

final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>((ref) {
  return LocaleNotifier(ref);
});
