# XeMCP Local

无需账号或服务器的 Android 本机客户端，包名为 `org.xemcp.offline`，可与正式版共存。首次引导后进入设备首页。内存与存储显示已用量和总量，返回应用时刷新。权限行打开系统设置，找不到厂商自启动入口时回退到应用详情。系统权限始终由用户决定。

「发送通知」要求本机确认。审批历史只保留本机最近 200 次通知操作的时间和结果，支持按日期或结果搜索、清空。不会导入正式版的账号、设备或远程审批数据。版本页读取包内日志，无云更新。Android 使用应用私有偏好设置，Web 只提供界面预览。

主题页提供三档液态玻璃质量和标签栏饱和度调节。点击预览背景即可循环切换八张照片，选择会保存在本机。[照片来源及许可](assets/README.md)

## Run

Use Flutter with Dart 3.14.4 or later in the 3.x series, JDK 21 and an Android 13+ device. Run from this directory.

```sh
flutter pub get
dart analyze lib test
flutter test
flutter build apk --debug
flutter run
```

The Android app reads local device, battery, display, memory, storage, audio, network type and power data. Returning from system settings refreshes the snapshot. To try the confirmation flow, enable notifications in system settings, choose Send notification, then allow or deny it. Search local history by date or result. No account, relay service or production signing files are required. Debug builds use Flutter's local debug key. Release signing is not configured.

Use `flutter run -d chrome` for the UI preview with in-memory preferences. Native features require Android. The standalone [Rust library](rust/src/lib.rs) normalizes device names and generates aliases. It is independent of the Android build. Test with `cargo test --manifest-path rust/Cargo.toml`.

## Source map

- [Dashboard](lib/ui/local_home.dart) and [Android implementation](android/app/src/main/kotlin/org/xemcp/offline/MainActivity.kt)
- [Local history](lib/core/local_history.dart), [search](lib/ui/local_history_page.dart) and [offline release notes](lib/ui/update_page.dart)
- [Theme controls](lib/ui/theme_page.dart) and [tab strip](lib/ui/main_shell.dart)
- [Onboarding](lib/ui/onboarding_screen.dart) and [shared widgets](lib/ui/widgets/)
- [Localization, preferences and input validation](lib/core/)
- [Widget and translation tests](test/)

[Apache License 2.0](../LICENSE.md) · [Security](../SECURITY.md)

## Contributors

[MineACEx](https://github.com/MineACEx) maintains XeMCP. ChatGPT and DeepSeek assisted with development. GitHub links ChatGPT’s commit attribution to [@codex](https://github.com/codex).

To check a UI change, run `flutter test test/demo_test.dart` for onboarding and `flutter test test/weight_test.dart` for layout, gestures and loading indicators. Run `flutter test test/locale_coverage_test.dart` after changing translations.
