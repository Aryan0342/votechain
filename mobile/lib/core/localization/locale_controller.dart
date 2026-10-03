import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/app_preferences.dart';

/// Languages the app is translated into.
abstract final class AppLanguages {
  static const english = Locale('en');
  static const urdu = Locale('ur');
  static const supported = [english, urdu];

  /// Urdu if the phone is set to Urdu, otherwise English.
  static Locale fromDevice() {
    final device = ui.PlatformDispatcher.instance.locale;
    return device.languageCode == 'ur' ? urdu : english;
  }
}

class LocaleState {
  const LocaleState({required this.locale, required this.chosen});

  final Locale locale;

  /// Whether the voter has confirmed a language (so the picker is not shown).
  final bool chosen;
}

class LocaleController extends StateNotifier<LocaleState> {
  LocaleController(this._preferences)
      : super(const LocaleState(locale: AppLanguages.english, chosen: false));

  final AppPreferences _preferences;

  /// Restores the saved language at start-up.
  Future<void> load() async {
    final code = await _preferences.readLanguageCode();
    if (code == null) return;

    state = LocaleState(
      locale: AppLanguages.supported.firstWhere(
        (locale) => locale.languageCode == code,
        orElse: () => AppLanguages.english,
      ),
      chosen: true,
    );
  }

  /// Switches the language on screen without saving it yet.
  void preview(Locale locale) {
    state = LocaleState(locale: locale, chosen: state.chosen);
  }

  /// Saves the chosen language.
  Future<void> confirm(Locale locale) async {
    state = LocaleState(locale: locale, chosen: true);
    await _preferences.saveLanguageCode(locale.languageCode);
  }
}

final localeControllerProvider =
    StateNotifierProvider<LocaleController, LocaleState>((ref) {
  return LocaleController(ref.watch(appPreferencesProvider));
});
