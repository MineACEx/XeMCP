import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class NativeBridge {
  static const channel = MethodChannel('xemcp/local');
  static bool get android =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  static final _memory = <String, String>{};
  static Future<String?> getPref(String key) async {
    if (android) {
      try {
        return await channel.invokeMethod<String>('get', key);
      } on MissingPluginException {}
    }
    return _memory[key];
  }

  static Future<void> setPref(String key, String value) async {
    if (android) {
      try {
        return await channel.invokeMethod<void>('put', {
          'key': key,
          'value': value,
        });
      } on MissingPluginException {}
    }
    _memory[key] = value;
  }

  static Future<Map<String, dynamic>> snapshot() async =>
      await channel.invokeMapMethod<String, dynamic>('snapshot') ?? {};
  static Future<bool> settings(String key) async =>
      await channel.invokeMethod<bool>('settings', key) ?? false;
  static Future<bool> notify(String message) async =>
      await channel.invokeMethod<bool>('notify', message) ?? false;
  static Future<String> getThemeMode() async =>
      await getPref('theme') ?? 'system';
  static Future<void> setThemeMode(String mode) => setPref('theme', mode);
  static Future<void> setEdgeDrag(bool enabled) =>
      setPref('edgeDrag', enabled.toString());
  static Future<void> setOnboardingDone(bool done) =>
      setPref('welcome', done.toString());
}
