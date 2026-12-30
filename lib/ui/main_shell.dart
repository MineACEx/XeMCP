import '../core/native_bridge.dart';
import '../core/updates.dart';
import 'widgets/type_weight.dart';
import 'widgets/g2_shape.dart';
import 'widgets/app_icon.dart';
import 'widgets/app_alert.dart';

import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;

import 'dart:async';

import '../core/app_locale.dart';
import '../core/app_theme.dart';
import '../core/config_sync.dart';
import '../core/relay.dart';
import 'widgets/palette.dart';
import 'widgets/glass.dart';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../core/auth_service.dart';
import '../core/api_client.dart';
import 'approvals_tab.dart';
import 'home_tab.dart';
import 'login_screen.dart';
import 'settings_tab.dart';
import 'widgets/app_route.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.session, this.auth});

  final UserSession session;
  final AuthService? auth;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late UserSession _session = widget.session;

  int _index = 0;
  bool _pairShowing = false;
  Timer? _noticeTimer;
  bool _noticePolling = false, _noticeDialogOpen = false, _endingSession = false;
  final _queuedNotices = <Map<String, String>>[];
  final _handledNoticeIds = <String>{};

  AuthService get _auth => widget.auth ?? AuthService.instance;

  @override
  void initState() {
    super.initState();
    DeviceRelay.instance.addListener(_onRelayChanged);
    if (widget.auth == null) {
      DeviceRelay.instance.start(_session);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_showNews());
      });
      unawaited(ConfigSync.instance.attach(AuthService.instance, _session));
      _noticeTimer = Timer.periodic(const Duration(seconds: 15), (_) {
        _drainLiveRelayNotices();
        unawaited(_pollNotices());
      });
    }
  }

  Future<void> _showNews() async {
    const key = 'announcement.muted.v1';
    try {
      final locale = LocaleScope.of(context).resolved;
      final muted = int.tryParse(await NativeBridge.getPref(key) ?? '') ?? 0;
      final notice = await Updates.instance.announcement(locale, muted);
      if (notice == null ||
          !mounted ||
          _index != 0 ||
          _pairShowing ||
          DeviceRelay.instance.requestId != null ||
          ModalRoute.isCurrentOf(context) != true) {
        return;
      }
      final mute = await showAppDialog<bool>(
        context: context,
        barrierDismissible: true,
        builder: (ctx) => AppAlert(
          title: Text(notice.title),
          content: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(ctx).height * .38,
            ),
            child: SingleChildScrollView(
              child: Text(
                notice.body,
                textAlign: TextAlign.start,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.45,
                  color: CupertinoColors.label.resolveFrom(ctx),
                ),
              ),
            ),
          ),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(tr(ctx, 'mute_notice')),
            ),
            CupertinoDialogAction(
              isDefaultAction: true,
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(tr(ctx, 'close')),
            ),
          ],
        ),
      );
      if (mute == true) await NativeBridge.setPref(key, notice.id.toString());
    } on Exception {
      // The optional notice must never block entry when offline.
    }
  }

  @override
  void dispose() {
    _noticeTimer?.cancel();
    DeviceRelay.instance.removeListener(_onRelayChanged);
    if (widget.auth == null) {
      DeviceRelay.instance.stop();
      unawaited(ConfigSync.instance.detach());
    }
    super.dispose();
  }

  void _onRelayChanged() {
    _drainLiveRelayNotices();
    final relay = DeviceRelay.instance;
    final pid = relay.pairId;
    if (pid != null && !_pairShowing && mounted) {
      unawaited(_showPairDialog(pid));
    }
  }

  void _rememberNotice(Map<String, dynamic> n) {
    final id = (n['id'] ?? '').toString();
    if (id.isEmpty || !_handledNoticeIds.add(id)) return;
    if (_handledNoticeIds.length > 128) {
      _handledNoticeIds.remove(_handledNoticeIds.first);
    }
    final kind = (n['kind'] ?? 'notice').toString();
    _queuedNotices.add({
      'id': id,
      'title': (n['title'] ?? '').toString(),
      'body': (n['body'] ?? '').toString(),
      'kind': kind == 'ban' || kind == 'kick' ? kind : 'notice',
    });
  }

  void _drainLiveRelayNotices() {
    final relay = DeviceRelay.instance;
    if (relay.noticeQueue.isEmpty) return;
    while (relay.noticeQueue.isNotEmpty) {
      _rememberNotice(relay.noticeQueue.removeAt(0));
    }
    unawaited(_drainNoticeQueue());
  }

  Future<void> _pollNotices() async {
    if (_noticePolling || _endingSession || !mounted || widget.auth != null) {
      return;
    }
    _noticePolling = true;
    try {
      final (items, updated) = await _auth.fetchMyNotices(_session);
      if (!mounted) return;
      _session = updated;
      final before = _queuedNotices.length;
      for (final m in items) {
        _rememberNotice(m);
      }
      if (_queuedNotices.length > before) {
        unawaited(_drainNoticeQueue());
      }
    } on ApiException catch (e) {
      if ((e.statusCode == 401 || e.statusCode == 403) && !_endingSession) {
        final hasPendingEnd = _queuedNotices.any(
          (n) => n['kind'] == 'ban' || n['kind'] == 'kick',
        );
        if (!hasPendingEnd) {
          final isBan = e.code == 'USER_DISABLED';
          _queuedNotices.add({
            'id': 'poll-${DateTime.now().millisecondsSinceEpoch}',
            'title': '',
            'body': '',
            'kind': isBan ? 'ban' : 'kick',
          });
          unawaited(_drainNoticeQueue());
        }
      }
    } catch (_) {
      // Offline or transient error: live relay push and the next tick still retry.
    } finally {
      _noticePolling = false;
    }
  }

  Future<void> _drainNoticeQueue() async {
    if (_noticeDialogOpen || _endingSession || !mounted) return;
    _noticeDialogOpen = true;
    try {
      while (_queuedNotices.isNotEmpty && mounted && !_endingSession) {
        if (_pairShowing || ModalRoute.isCurrentOf(context) != true) {
          await Future<void>.delayed(const Duration(seconds: 2));
          continue;
        }
        final n = _queuedNotices.removeAt(0);
        final kind = n['kind'] ?? 'notice';
        final isEnd = kind == 'ban' || kind == 'kick';
        final loc = LocaleScope.of(context);
        final title = (n['title'] ?? '').isNotEmpty
            ? n['title']!
            : loc.t(
                kind == 'ban'
                    ? 'notice_ban_title'
                    : kind == 'kick'
                    ? 'notice_kick_title'
                    : 'notice_default_title',
              );
        final body = (n['body'] ?? '').isNotEmpty
            ? n['body']!
            : loc.t(
                kind == 'ban'
                    ? 'notice_ban_body'
                    : kind == 'kick'
                    ? 'notice_kick_body'
                    : 'notice_default_title',
              );
        await _showNoticeModal(title, body, loc.t('ok'));
        if (!mounted) return;
        if (isEnd) {
          _queuedNotices.clear();
          await _endSessionAndGoLogin();
          return;
        }
      }
    } finally {
      _noticeDialogOpen = false;
    }
  }

  Future<void> _showNoticeModal(String title, String body, String okText) {
    Widget buildContent(BuildContext ctx) => ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(ctx).height * .32,
      ),
      child: SingleChildScrollView(
        child: Text(
          body,
          textAlign: TextAlign.start,
          style: TextStyle(
            fontSize: 14,
            height: 1.45,
            color: CupertinoColors.label.resolveFrom(ctx),
          ),
        ),
      ),
    );
    if (CardCorners.isModern(context)) {
      return showAppDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AppAlert(
          title: Text(title),
          content: buildContent(ctx),
          actions: [
            CupertinoDialogAction(
              isDefaultAction: true,
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(okText),
            ),
          ],
        ),
      );
    }
    return showCupertinoDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(title),
        content: buildContent(ctx),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(okText),
          ),
        ],
      ),
    );
  }

  Future<void> _endSessionAndGoLogin() async {
    if (_endingSession) return;
    _endingSession = true;
    DeviceRelay.instance.stop();
    try {
      await ConfigSync.instance.detach(resetLocal: true);
    } catch (_) {}
    try {
      await _auth.logout(_session);
    } catch (_) {}
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      AppRoute<void>(builder: (_) => LoginScreen(auth: widget.auth)),
      (route) => false,
    );
  }

  Future<void> _showPairDialog(String pid) async {
    if (_pairShowing) return;
    _pairShowing = true;
    try {
      final allow = await showAppDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => ListenableBuilder(
          listenable: DeviceRelay.instance,
          builder: (ctx, _) {
            final relay = DeviceRelay.instance;
            if (relay.pairId != pid) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (ctx.mounted) Navigator.of(ctx).pop(null);
              });
            }
            return AppAlert(
              title: Text(tr(ctx, 'pair_title')),
              content: Text(
                trArgs(ctx, 'pair_body', {'label': relay.pairLabel ?? ''}),
              ),
              actions: [
                CupertinoDialogAction(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: Text(tr(ctx, 'pair_deny')),
                ),
                CupertinoDialogAction(
                  isDefaultAction: true,
                  onPressed: () => Navigator.of(ctx).pop(true),
                  child: Text(tr(ctx, 'pair_allow')),
                ),
              ],
            );
          },
        ),
      );
      if (allow != null) await DeviceRelay.instance.resolvePairing(pid, allow);
    } finally {
      _pairShowing = false;
    }
  }

  void _handleSessionChanged(UserSession next) {
    if (!mounted) return;
    ConfigSync.instance.updateSession(next);
    setState(() => _session = next);
  }

  void _selectTab(int index) {
    if (index == _index) return;
    setState(() => _index = index);
  }

  Future<void> _logout() async {
    final confirmed = await showAppDialog<bool>(
      context: context,
      builder: (ctx) => AppAlert(
        title: Text(tr(ctx, 'logout')),
        content: Text(tr(ctx, 'logout_confirm_body')),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(tr(ctx, 'cancel')),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(tr(ctx, 'logout')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    DeviceRelay.instance.stop();
    if (widget.auth == null) {
      await ConfigSync.instance.detach(resetLocal: true);
    }
    await _auth.logout(_session);
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      AppRoute<void>(builder: (_) => LoginScreen(auth: widget.auth)),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final duration = Duration(milliseconds: reduced ? 0 : 220);
    final pages = [
      HomeTab(
        session: _session,
        auth: widget.auth,
        onSessionChanged: _handleSessionChanged,
      ),
      const ApprovalsTab(),
      SettingsTab(
        session: _session,
        auth: widget.auth,
        onSessionChanged: _handleSessionChanged,
        onLogout: _logout,
      ),
    ];
    return ColoredBox(
      color: pageBackground(context),
      child: Stack(
        children: [
          Positioned.fill(
            child: ListenableBuilder(
              listenable: AppTheme.instance,
              builder: (context, _) {
                final scroll = AppTheme.instance.scrollTabs;
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    for (var i = 0; i < pages.length; i++)
                      TweenAnimationBuilder<double>(
                        tween: Tween(end: _index.toDouble()),
                        duration: scroll && !reduced
                            ? const Duration(milliseconds: 390)
                            : Duration.zero,
                        curve: const Cubic(.22, .76, .16, 1),
                        builder: (context, v, child) => FractionalTranslation(
                          translation: Offset(
                            scroll
                                ? (i - v) *
                                      (Directionality.of(context) ==
                                              TextDirection.rtl
                                          ? -1
                                          : 1)
                                : 0,
                            0,
                          ),
                          child: Opacity(
                            opacity: scroll && (i - v).abs() >= 1 ? 0 : 1,
                            child: child,
                          ),
                        ),
                        child: IgnorePointer(
                          ignoring: i != _index,
                          child: ExcludeFocus(
                            excluding: i != _index,
                            child: ExcludeSemantics(
                              excluding: i != _index,
                              child: AnimatedOpacity(
                                opacity: scroll || i == _index ? 1 : 0,
                                duration: scroll ? Duration.zero : duration,
                                curve: Curves.easeOut,
                                child: TickerMode(
                                  enabled: i == _index,
                                  child: RepaintBoundary(child: pages[i]),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: bottomInset + 10,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: ListenableBuilder(
                  listenable: Listenable.merge([
                    AppTheme.instance,
                    DeviceRelay.instance,
                    AppTheme.instance.glassRevision,
                  ]),
                  builder: (context, _) => AppTabStrip(
                    index: _index,
                    select: _selectTab,
                    duration: duration,
                    showApprovalBadge:
                        AppTheme.instance.approvalBadge &&
                        DeviceRelay.instance.requestId != null,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AppTabStrip extends StatefulWidget {
  const AppTabStrip({
    super.key,
    required this.index,
    required this.select,
    required this.duration,
    required this.showApprovalBadge,
    this.previewSearch = false,
  });
  final int index;
  final ValueChanged<int> select;
  final Duration duration;
  final bool showApprovalBadge, previewSearch;
  @override
  State<AppTabStrip> createState() => _AppTabStripState();
}

class _AppTabStripState extends State<AppTabStrip> {
  double? drag;
  final _pill = GlobalKey();
  int? _pointer;
  double _origin = 0;
  double _start = 0;
  void _release() {
    if (mounted) {
      setState(() {
        _pointer = null;
        drag = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const tabs = [
      ('home', CupertinoIcons.house, CupertinoIcons.house_fill),
      ('approvals', CupertinoIcons.tray, CupertinoIcons.tray_fill),
      ('settings', CupertinoIcons.gear_alt, CupertinoIcons.gear_alt_fill),
    ];
    final blue = CupertinoColors.activeBlue.resolveFrom(context);

    if (AppTheme.instance.liquid) {
      Widget icon(int i, IconData data) {
        if (i != 1 || !widget.showApprovalBadge) return AppIcon(data);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            AppIcon(data),
            const Positioned(
              right: -2,
              top: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFFF3B30),
                ),
                child: SizedBox.square(
                  key: ValueKey("approval-dot"),
                  dimension: 9,
                ),
              ),
            ),
          ],
        );
      }

      final dark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
      final foreground = CupertinoColors.label.resolveFrom(context);
      final base = glassSettings(context);
      final alpha = base.glassColor.a;
      final sat = AppTheme.instance.saturation;
      final material = base.copyWith(
        saturation: sat,
        glassColor: base.glassColor.withValues(alpha: alpha * .78),
      );
      final bar = lg.GlassTabBar.bottom(
        spacing: 8,
        key: ValueKey(CupertinoTheme.brightnessOf(context)),
        quality: actionQuality,
        backgroundQuality: actionQuality,
        unselectedIconColor: foreground,
        unselectedLabelColor: foreground,
        indicatorColor: dark
            ? const Color(0x29FFFFFF)
            : const Color(0x19000000),
        horizontalPadding: 0,
        verticalPadding: 0,
        barHeight: 64,
        extraButton: widget.previewSearch
            ? lg.GlassTabBarExtraButton(
                icon: Icon(CupertinoIcons.search, size: 25, color: foreground),
                size: 64,
                label: tr(context, '搜索'),
                onTap: () {},
              )
            : null,
        // Keep the library capsule sentinel during drag and bloom.
        iconSize: 23,
        iconLabelSpacing: 2,
        glowOpacity: enhancedGlass ? 0.6 : 0,
        pressScale: MediaQuery.disableAnimationsOf(context) ? 1 : 1.015,
        settings: dark
            ? material.copyWith(
                glassColor: const Color(0xFF1C1C1E)
                    .withValues(alpha: .18 + .76 * material.glassColor.a),
              )
            : material,
        indicatorSettings: lensSettings,
        selectedIconColor: foreground,
        selectedLabelColor: foreground,
        tabs: [
          for (var i = 0; i < tabs.length; i++)
            lg.GlassTab(
              icon: icon(i, tabs[i].$2),
              activeIcon: icon(i, tabs[i].$3),
              label: tr(context, tabs[i].$1),
            ),
        ],
        selectedIndex: widget.index,
        onTabSelected: widget.select,
      );
      if (!widget.previewSearch) return bar;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          bar,
          PositionedDirectional(
            end: 0,
            top: 0,
            bottom: 0,
            width: 64,
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              excludeFromSemantics: true,
              onLongPressStart: (_) {},
              onVerticalDragStart: (_) {},
              onHorizontalDragStart: (_) {},
            ),
          ),
        ],
      );
    }
    final pos = drag ?? widget.index.toDouble();
    final selected = widget.index;
    final neutral = CupertinoColors.secondaryLabel.resolveFrom(context);
    return PhysicalShape(
      clipper: const ShapeBorderClipper(shape: SmoothCapsule()),
      color: const Color(0x00000000),
      shadowColor: const Color(0x550A1324),
      elevation: 5,
      child: Glass(
        capsule: true,
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: LayoutBuilder(
            builder: (context, bounds) {
              final width = bounds.maxWidth / 3;
              void track(double x) {
                if (_pointer != null) {
                  setState(
                    () =>
                        drag = (_start + (x - _origin) / width).clamp(0.0, 2.0),
                  );
                }
              }

              return Listener(
                onPointerDown: (e) {
                  if (_pointer != null) return;
                  final box =
                      _pill.currentContext?.findRenderObject() as RenderBox?;
                  if (box == null) return;
                  final point = box.globalToLocal(e.position);
                  if (!RRect.fromRectAndRadius(
                    Offset.zero & box.size,
                    Radius.circular(box.size.height / 2),
                  ).contains(point)) {
                    return;
                  }
                  _origin = e.position.dx;
                  _start =
                      (box.localToGlobal(Offset.zero).dx -
                          _origin +
                          e.localPosition.dx) /
                      width;
                  setState(() => _pointer = e.pointer);
                },
                onPointerUp: (e) {
                  if (e.pointer == _pointer && drag == null) _release();
                },
                onPointerCancel: (e) {
                  if (e.pointer == _pointer) _release();
                },
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragStart: (e) => track(e.globalPosition.dx),
                  onHorizontalDragUpdate: (e) => track(e.globalPosition.dx),
                  onHorizontalDragCancel: _release,
                  onHorizontalDragEnd: (_) {
                    final target = drag?.round();
                    _release();
                    if (target != null) widget.select(target);
                  },
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: AnimatedAlign(
                          duration: drag == null
                              ? widget.duration
                              : Duration.zero,
                          curve: Curves.easeOutCubic,
                          alignment: Alignment(pos - 1, 0),
                          child: FractionallySizedBox(
                            widthFactor: 1 / 3,
                            heightFactor: 1,
                            child: AnimatedScale(
                              scale: _pointer == null ? 1 : .91,
                              duration: widget.duration == Duration.zero
                                  ? Duration.zero
                                  : Duration(
                                      milliseconds: _pointer == null
                                          ? 190
                                          : 100,
                                    ),
                              curve: Curves.easeOutCubic,
                              child: DecoratedBox(
                                key: _pill,
                                decoration: ShapeDecoration(
                                  shape: const SmoothCapsule(),
                                  color: blue.withValues(alpha: .13),
                                ),
                                child: const SizedBox.expand(),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          for (var i = 0; i < tabs.length; i++)
                            Expanded(
                              child: Semantics(
                                button: true,
                                selected: i == widget.index,
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => widget.select(i),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 6,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Stack(
                                          clipBehavior: Clip.none,
                                          children: [
                                            AppIcon(
                                              i == selected
                                                  ? tabs[i].$3
                                                  : tabs[i].$2,
                                              size: 22,
                                              color: i == selected
                                                  ? blue
                                                  : neutral,
                                            ),
                                            if (i == 1 &&
                                                widget.showApprovalBadge)
                                              Positioned(
                                                right: -3,
                                                top: -1,
                                                child: Container(
                                                  width: 9,
                                                  height: 9,
                                                  decoration: BoxDecoration(
                                                    color: const Color(
                                                      0xFFFF3B30,
                                                    ),
                                                    shape: BoxShape.circle,
                                                    border: Border.all(
                                                      color: CupertinoColors
                                                          .systemBackground
                                                          .resolveFrom(context),
                                                      width: 1.5,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        SizedBox(
                                          height: 15,
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              tr(context, tabs[i].$1),
                                              maxLines: 1,
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: i == selected
                                                    ? blue
                                                    : neutral,
                                              ).withAppWeight(context),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
