import 'package:shared_preferences/shared_preferences.dart';

class PrefsService {
  PrefsService._();

  // Semua key di satu tempat agar tidak salah ketik
  static const _kOnboarding = 'onboarding_done';
  static const _kUsername = 'username';
  static const _kLoginAt = 'login_at';
  static const _kDarkMode = 'dark_mode';

  static late SharedPreferencesWithCache _prefs;

  /// Dipanggil SEKALI di main() sebelum runApp().
  static Future<void> init() async {
    _prefs = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        allowList: {_kOnboarding, _kUsername, _kLoginAt, _kDarkMode},
      ),
    );
  }

  // --- Onboarding ---
  static bool isOnboardingDone() => _prefs.getBool(_kOnboarding) ?? false;

  static Future<void> setOnboardingDone() =>
      _prefs.setBool(_kOnboarding, true);

  // --- Sesi login ---
  static String? getUsername() => _prefs.getString(_kUsername);

  static bool isLoggedIn() => getUsername() != null;

  static DateTime? getLoginAt() {
    final raw = _prefs.getString(_kLoginAt);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  static Future<void> saveLoginSession(String username) async {
    await _prefs.setString(_kUsername, username);
    await _prefs.setString(
      _kLoginAt,
      DateTime.now().toIso8601String(),
    );
  }

  // --- Tema (Dark Mode) ---
  static bool isDarkMode() => _prefs.getBool(_kDarkMode) ?? false;

  static Future<void> setDarkMode(bool v) => _prefs.setBool(_kDarkMode, v);

  /// Logout: hapus data sesi saja, flag onboarding tetap.
  static Future<void> clearSession() async {
    await _prefs.remove(_kUsername);
    await _prefs.remove(_kLoginAt);
  }

  /// Untuk pengujian: kembali ke kondisi baru install.
  static Future<void> resetAll() => _prefs.clear();
}