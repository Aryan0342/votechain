import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Small on-device flags that survive app restarts: the language the voter
/// picked and whether the onboarding has been shown.
class AppPreferences {
  AppPreferences({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
              webOptions: WebOptions(
                dbName: 'VoteChainSecureStorage',
                publicKey: 'VoteChainSecureStorage',
              ),
            );

  static const _languageKey = 'votechain_language_code';
  static const _onboardingSeenKey = 'votechain_onboarding_seen';

  final FlutterSecureStorage _storage;

  Future<String?> readLanguageCode() async {
    try {
      return await _storage.read(key: _languageKey);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveLanguageCode(String code) async {
    try {
      await _storage.write(key: _languageKey, value: code);
    } catch (_) {
      // A failed write only means the language is asked again next launch.
    }
  }

  Future<bool> readOnboardingSeen() async {
    try {
      return await _storage.read(key: _onboardingSeenKey) == 'true';
    } catch (_) {
      return false;
    }
  }

  Future<void> saveOnboardingSeen() async {
    try {
      await _storage.write(key: _onboardingSeenKey, value: 'true');
    } catch (_) {
      // Worst case the onboarding is shown once more.
    }
  }
}

final appPreferencesProvider = Provider<AppPreferences>(
  (ref) => AppPreferences(),
);
