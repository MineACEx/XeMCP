import 'package:flutter/foundation.dart';

import 'native_bridge.dart';

/// Persisted appearance preference: system | light | dark.
class AppTheme extends ChangeNotifier {
  AppTheme._();

  static final AppTheme instance = AppTheme._();

  String _mode = 'system';

  int fontWeight = 400;
  void previewWeight(double step) {
    final next = 300 + step.round().clamp(0, 400);
    if (next == fontWeight) return;
    fontWeight = next;
    notifyListeners();
  }

  Future<void> saveWeight() =>
      NativeBridge.setPref('font_weight_v1', fontWeight.toString());
  bool scrollTabs = false;
  Future<void> setScrollTabs(bool value) async {
    if (scrollTabs == value) return;
    scrollTabs = value;
    notifyListeners();
    await NativeBridge.setPref('scroll_tabs_v1', value ? '1' : '0');
  }

  bool systemBack = false;
  Future<void> setSystemBack(bool enabled) async {
    systemBack = enabled;
    await NativeBridge.setEdgeDrag(!enabled);
    notifyListeners();
    await NativeBridge.setPref('system_back', enabled ? '1' : '0');
  }

  bool approvalBadge = true;
  Future<void> setApprovalBadge(bool enabled) async {
    if (approvalBadge == enabled) return;
    approvalBadge = enabled;
    notifyListeners();
    await NativeBridge.setPref('approval_badge_v1', enabled ? '1' : '0');
  }

  int previewPhoto = 0;
  Future<void> setPreviewPhoto(int index) async {
    previewPhoto = index;
    await NativeBridge.setPref('preview_photo_v1', '$index');
  }

  int glassLevel = 1;
  Future<void> setGlassLevel(int level) async {
    if (level < 0 || level > 2 || level == glassLevel) return;
    glassLevel = level;
    glassRevision.value++;
    notifyListeners();
    await NativeBridge.setPref('glass_level_v1', '$level');
  }

  final glassRevision = ValueNotifier<int>(0);
  bool liquid = true;
  double _classicBlur = 24,
      _classicAlpha = .72,
      _liquidBlur = 14,
      _liquidAlpha = .32;
  Future<void> changeMaterial(bool enabled) async {
    if (liquid == enabled) return;
    liquid = enabled;
    previewGlass(
      enabled ? _liquidBlur : _classicBlur,
      enabled ? _liquidAlpha : _classicAlpha,
    );
    notifyListeners();
    await saveGlass();
  }

  double get classicBlur => _classicBlur;
  double get classicAlpha => _classicAlpha;

  double blur = 14;
  double alpha = .32;
  double refraction = .68;
  double saturation = 1.5;
  void previewSaturation(double value) {
    saturation = value.clamp(0, 3);
    glassRevision.value++;
  }

  void previewGlass(double sigma, double opacity, [double? bend]) {
    blur = sigma.clamp(0.0, 100.0);
    alpha = opacity.clamp(0.0, 1.0);
    refraction = (bend ?? refraction).clamp(0.0, 1.0);
    if (liquid) {
      _liquidBlur = blur;
      _liquidAlpha = alpha;
    } else {
      _classicBlur = blur;
      _classicAlpha = alpha;
    }
    glassRevision.value++;
  }

  Future<void> saveGlass() => NativeBridge.setPref(
    'glass_v1',
    '$_liquidBlur,$_liquidAlpha,$refraction,$_classicBlur,$_classicAlpha,${liquid ? 1 : 0},$saturation',
  );

  String get mode => _mode;

  Future<void> load() async {
    previewPhoto =
        int.tryParse(await NativeBridge.getPref('preview_photo_v1') ?? '') ?? 0;
    final savedLevel = int.tryParse(
      await NativeBridge.getPref('glass_level_v1') ?? '',
    );
    glassLevel = savedLevel != null && savedLevel >= 0 && savedLevel <= 2
        ? savedLevel
        : 1;
    final storedWeight = int.tryParse(
      await NativeBridge.getPref('font_weight_v1') ?? '',
    );
    fontWeight =
        storedWeight != null && storedWeight >= 300 && storedWeight <= 700
        ? storedWeight
        : 400;
    scrollTabs = await NativeBridge.getPref('scroll_tabs_v1') == '1';
    systemBack = await NativeBridge.getPref('system_back') == '1';
    approvalBadge = await NativeBridge.getPref('approval_badge_v1') != '0';
    final parts = (await NativeBridge.getPref('glass_v1'))?.split(',');
    if (parts != null && parts.length >= 2) {
      final sigma = double.tryParse(parts.first);
      final opacity = double.tryParse(parts[1]);
      if (sigma != null &&
          sigma.isFinite &&
          opacity != null &&
          opacity.isFinite) {
        final sat = parts.length > 6 ? double.tryParse(parts[6]) : null;
        saturation = sat != null && sat.isFinite ? sat.clamp(0, 3) : 1.5;
        final bend = parts.length > 2 ? double.tryParse(parts[2]) : null;
        if (parts.length == 2) {
          _classicBlur = sigma.clamp(0.0, 100.0);
          _classicAlpha = opacity;
        }
        if (parts.length >= 6) {
          _classicBlur = (double.tryParse(parts[3]) ?? 24).clamp(0.0, 100.0);
          _classicAlpha = (double.tryParse(parts[4]) ?? .72).clamp(0.0, 1.0);
        }
        liquid = true;
        previewGlass(
          sigma,
          opacity,
          bend != null && bend.isFinite ? bend : .68,
        );
        if (parts.length >= 6 && parts[5] == '0') {
          liquid = false;
          previewGlass(_classicBlur, _classicAlpha);
        }
      }
    }
    final stored = await NativeBridge.getThemeMode();
    if (stored == 'light' || stored == 'dark' || stored == 'system') {
      _mode = stored;
      notifyListeners();
    }
  }

  Future<void> setMode(String mode) async {
    if (mode != 'light' && mode != 'dark' && mode != 'system') return;
    if (_mode == mode) return;
    _mode = mode;
    notifyListeners();
    await NativeBridge.setThemeMode(mode);
  }
}
