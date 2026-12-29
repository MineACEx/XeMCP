/// In-memory preferences. Replace this adapter for persistent storage.
class NativeBridge {
  static final _prefs = <String, String>{};
  static Future<String?> getPref(String key) async => _prefs[key];
  static Future<void> setPref(String key, String value) async {
    _prefs[key] = value;
  }

  static Future<String> getThemeMode() async => _prefs['theme'] ?? 'system';
  static Future<void> setThemeMode(String mode) => setPref('theme', mode);
  static Future<void> setEdgeDrag(bool enabled) =>
      setPref('edgeDrag', enabled.toString());
  static Future<void> setOnboardingDone(bool done) =>
      setPref('welcome', done.toString());
}
