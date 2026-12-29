import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import '../core/app_locale.dart';
import '../core/native_bridge.dart';
import '../core/local_history.dart';
import 'language_page.dart';
import 'theme_page.dart';
import 'update_page.dart';
import 'local_history_page.dart';
import 'widgets/app_route.dart';
import 'widgets/scroll_collapse_page.dart';
import 'widgets/inset_section.dart';
import 'widgets/g2_button.dart';

String capacity(Object? raw) {
  if (raw is! Map) return '—';
  final total = raw['totalBytes'], free = raw['availableBytes'];
  if (total is! num || free is! num || total <= 0 || free < 0 || free > total)
    return '—';
  String gib(num bytes) => (bytes / 1073741824).toStringAsFixed(1);
  return '${gib(total - free)} / ${gib(total)} GiB';
}

class LocalHome extends StatefulWidget {
  const LocalHome({super.key});
  @override
  State<LocalHome> createState() => _LocalState();
}

class _LocalState extends State<LocalHome> with WidgetsBindingObserver {
  Map<String, dynamic>? data;
  bool busy = false, failed = false, asking = false;
  Decision? last;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted)
        precacheImage(ThemePage.photos[ThemePage.currentPhoto], context);
    });
    refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) refresh();
  }

  Future<void> refresh() async {
    if (!NativeBridge.android || busy) return;
    setState(() {
      busy = true;
      failed = false;
    });
    try {
      final result = await NativeBridge.snapshot();
      if (mounted) setState(() => data = result);
    } on MissingPluginException {
      if (mounted) setState(() => failed = true);
    } on PlatformException {
      if (mounted) setState(() => failed = true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> openSettings(String key) async {
    try {
      final opened = await NativeBridge.settings(key);
      if (!opened && mounted) setState(() => failed = true);
    } on PlatformException {
      if (mounted) setState(() => failed = true);
    }
  }

  Future<void> send() async {
    if (asking) return;
    setState(() => asking = true);
    try {
      final confirmed = await askLocal(context, tr(context, '发送通知'));
      if (confirmed == null || !mounted) return;
      var result = Decision.denied;
      if (confirmed) {
        try {
          final ok = await NativeBridge.notify(tr(context, '已允许'));
          result = ok ? Decision.allowed : Decision.blocked;
        } on PlatformException {
          result = Decision.failed;
        }
      }
      await LocalHistory.append(result);
      if (mounted) setState(() => last = result);
    } on PlatformException {
      if (mounted) setState(() => failed = true);
    } finally {
      if (mounted) setState(() => asking = false);
    }
  }

  void push(Widget page) =>
      Navigator.of(context).push(AppRoute<void>(builder: (_) => page));
  @override
  Widget build(BuildContext context) {
    String t(String key) => tr(context, key);
    final d = data;
    Widget link(String key, IconData icon, Widget page) =>
        SettingRow(title: t(key), icon: icon, onTap: () => push(page));
    Widget setting(String key, String label) {
      final state = d?[key];
      return SettingRow(
        title: t(label),
        trailing: state is bool
            ? Text(t(state ? 'badge_on' : 'badge_off'))
            : null,
        onTap: () => openSettings(key),
      );
    }

    return ScrollCollapsePage(
      lazy: true,
      title: 'XeMCP Local',
      children: [
        InsetCard(
          children: [
            link('theme', CupertinoIcons.paintbrush, const ThemePage()),
            link('language', CupertinoIcons.globe, const LanguagePage()),
            SettingRow(
              title: updateText(context, 4),
              icon: CupertinoIcons.doc_text,
              onTap: () => push(const UpdatePage()),
            ),
          ],
        ),
        if (NativeBridge.android) ...[
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(child: SectionHeader(t('device_info'))),
              CupertinoButton(
                onPressed: busy ? null : refresh,
                child: busy
                    ? const CupertinoActivityIndicator()
                    : const Icon(CupertinoIcons.refresh),
              ),
            ],
          ),
          if (failed)
            CupertinoButton(
              onPressed: refresh,
              child: Text(t('load_failed_retry')),
            ),
          if (d != null) ...[
            InsetCard(children: deviceRows(context, d)),
            const SizedBox(height: 20),
            SectionHeader(t('permissions')),
            InsetCard(
              children: [
                setting('notifications', 'perm_notification'),
                setting('battery', 'perm_battery'),
                setting('startup', 'perm_autostart'),
                setting('write', 'perm_write_settings'),
              ],
            ),
            const SizedBox(height: 20),
            G2FilledButton(label: t('发送通知'), onPressed: asking ? null : send),
            if (last != null)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(decisionText(context, last!)),
              ),
            const SizedBox(height: 14),
            InsetCard(
              children: [
                link('审批历史', CupertinoIcons.clock, const LocalHistoryPage()),
              ],
            ),
          ],
        ] else
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text('Android 13+ · Device tools'),
          ),
      ],
    );
  }
}

List<Widget> deviceRows(BuildContext context, Map<String, dynamic> d) {
  String t(String key) => tr(context, key);
  Widget info(String key, String value) =>
      InfoRow(label: t(key), value: value, boldLabel: true);
  final display = d['display'],
      network = d['network'],
      audio = d['audio'],
      power = d['power'],
      clock = d['clock'];
  final percent = d['batteryPercent'];
  final temp = d['batteryCelsius'];
  return [
    info('device_name', '${d["marketName"] ?? d["model"] ?? "—"}'),
    info('Android', '${d["androidRelease"]} · API ${d["androidSdk"]}'),
    info('Linux', '${d["kernel"]}'),
    info('CPU', (d['abis'] as List?)?.firstOrNull?.toString() ?? '—'),
    info(
      '电池健康',
      [
        if (percent is int && percent >= 0 && percent <= 100) '$percent%',
        if (d['charging'] == true) '⚡',
        if (temp is num) '$temp °C',
      ].join('  '),
    ),
    info('内存用量', capacity(d['memory'])),
    info('存储空间', capacity(d['storage'])),
    if (display is Map)
      info(
        '屏幕参数',
        '${display["width"]} × ${display["height"]} · ${(display["refreshHz"] as num).round()} Hz',
      ),
    if (audio is Map) info('音量状态', '${audio["music"]} / ${audio["maximum"]}'),
    if (power is Map)
      info(
        '省电和温控状态',
        '${t(power["powerSave"] == true ? "badge_on" : "badge_off")} · ${power["thermalStatus"]}',
      ),
    if (network is Map)
      info(
        '网络类型',
        network['wifi'] == true
            ? 'Wi-Fi'
            : network['cellular'] == true
            ? 'SIM'
            : network['validated'] == true
            ? 'IP'
            : '—',
      ),
    if (clock is Map)
      info(
        '系统时间',
        '${DateTime.fromMillisecondsSinceEpoch(clock["utcMillis"] as int).toString().split(".").first} · ${clock["zone"]}',
      ),
  ];
}
