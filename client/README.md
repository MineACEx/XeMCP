# XeMCP · Flutter client components

独立演示从引导页进入主题设置，支持切换材质、调节字重、预览底部导航。可在本地运行，无需账号或服务器。偏好保存在内存中，重启后重置。示例使用 Cupertino 图标和渐变背景代替正式版图片资源。

The demo opens onboarding and then Theme settings. It uses in-memory preferences, Cupertino icons and a gradient preview. It contains no authentication, relay, native device access or release tooling.

## Run

Use Flutter with Dart 3.14.4 or later in the 3.x series. From this directory run the following commands.

```sh
flutter pub get
flutter analyze lib test
flutter test
flutter run -d chrome
```

For Android, generate a local host in a disposable copy with `flutter create --platforms=android --project-name xe_mcp .` and run `flutter run`. Keep generated platform files out of contributions.

## Source map

- [Theme controls](lib/ui/theme_page.dart) and [tab strip](lib/ui/main_shell.dart)
- [Onboarding](lib/ui/onboarding_screen.dart) and [shared widgets](lib/ui/widgets/)
- [Localization, preferences and input validation](lib/core/)
- [Widget and translation tests](test/)

[Apache License 2.0](../LICENSE.md) · [Security](../SECURITY.md)

## Contributors

[MineACEx](https://github.com/MineACEx) maintains XeMCP. ChatGPT and DeepSeek assisted with development. GitHub links ChatGPT’s commit attribution to [@codex](https://github.com/codex).

To check a UI change, run `flutter test test/demo_test.dart` for onboarding and `flutter test test/weight_test.dart` for layout, gestures and loading indicators. Run `flutter test test/locale_coverage_test.dart` after changing translations.
