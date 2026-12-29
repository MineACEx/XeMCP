import 'widgets/type_weight.dart';
import '../core/app_locale.dart';
import 'widgets/app_icon.dart';
import 'widgets/palette.dart';
import 'widgets/welcome.dart';

import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import '../core/native_bridge.dart';
import 'theme_page.dart';
import 'widgets/g2_button.dart';
import 'widgets/g2_shape.dart';
import 'widgets/app_route.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.onFinished});

  /// When provided, called instead of persisting the flag and replacing the
  /// route with [ThemePage].
  final VoidCallback? onFinished;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  );
  bool _started = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _intro.value = 1;
    } else if (!_started) {
      _intro.forward();
    }
    _started = true;
  }

  final PageController _controller = PageController();
  int _index = 0;

  static const int _pageCount = 5;

  bool get _isLast => _index == _pageCount - 1;

  @override
  void dispose() {
    _intro.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _finish() {
    if (widget.onFinished != null) {
      widget.onFinished!();
      return;
    }
    // Fire-and-forget: navigation must not wait on the platform channel.
    unawaited(NativeBridge.setOnboardingDone(true));
    Navigator.of(context).pushAndRemoveUntil(
      AppRoute<void>(builder: (_) => const ThemePage()),
      (route) => false,
    );
  }

  void _next() {
    if (_isLast) {
      HapticFeedback.mediumImpact();
      _finish();
      return;
    }
    HapticFeedback.selectionClick();
    _controller.nextPage(
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  void _skip() {
    HapticFeedback.selectionClick();
    _finish();
  }

  @override
  Widget build(BuildContext context) {
    final first = _index == 0;
    final dark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    final reveal = _intro.drive(
      CurveTween(curve: const Interval(.85, 1, curve: Curves.easeOut)),
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: first || dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: CupertinoPageScaffold(
        backgroundColor: pageBackground(context),
        child: Stack(
          fit: StackFit.expand,
          children: [
            WelcomeBackdrop(animation: _intro, pages: _controller),
            PageView(
              controller: _controller,
              onPageChanged: (i) {
                if (i != 0 && !_intro.isCompleted) _intro.value = 1;
                setState(() => _index = i);
              },
              children: [
                Welcome(animation: _intro, paintTide: false),
                for (final page in [
                  _OnboardingPage(
                    hero: _HeroIcon(
                      icon: CupertinoIcons.antenna_radiowaves_left_right,
                      colors: [Color(0xFF30B0C7), Color(0xFF007AFF)],
                      size: 88,
                    ),
                    title: tr(context, '无需公网，也能连接'),
                    body: tr(context, '中继接入后，手机将主动建立加密长连接，\n无需公网 IP，也不用开放端口。'),
                    card: _FlowCard(),
                  ),
                  _OnboardingPage(
                    hero: _HeroIcon(
                      icon: CupertinoIcons.lock_shield,
                      colors: [Color(0xFFAF52DE), Color(0xFF5856D6)],
                      size: 88,
                    ),
                    title: tr(context, '三档权限，按需授权'),
                    body: tr(
                      context,
                      '沙箱运行、Shizuku · ADB 与 ROOT 均为真实能力，\n按需申请、分级审批。',
                    ),
                    card: _TierCard(),
                  ),
                  _OnboardingPage(
                    hero: _HeroIcon(
                      icon: CupertinoIcons.tray,
                      colors: [Color(0xFF34C759), Color(0xFF30B0C7)],
                      size: 88,
                    ),
                    title: tr(context, '每一次写入，由你决定'),
                    body: tr(
                      context,
                      '新控制端首次控制前需要在本机确认配对，\n之后按只读、写入、删除与高危策略分别处理。',
                    ),
                    card: _ApprovalCard(),
                  ),
                  _OnboardingPage(
                    hero: _HeroIcon(
                      icon: CupertinoIcons.checkmark_circle,
                      colors: [Color(0xFF34C759), Color(0xFF007AFF)],
                    ),
                    title: tr(context, '准备就绪'),
                    body: tr(
                      context,
                      '登录并绑定本机后，即可查看机型渲染图与设备信息，\n并随时管理配对、语言、主题与审批偏好。',
                    ),
                  ),
                ])
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 44, bottom: 108),
                      child: page,
                    ),
                  ),
              ],
            ),
            SafeArea(
              child: Column(
                children: [
                  SizedBox(
                    height: CardCorners.isModern(context) ? 84 : 44,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: AnimatedOpacity(
                        opacity: _isLast ? 0 : 1,
                        duration: const Duration(milliseconds: 200),
                        child: IgnorePointer(
                          ignoring: _isLast,
                          child: CardCorners.isModern(context)
                              ? Padding(
                                  padding: const EdgeInsets.only(right: 26),
                                  child: ListenableBuilder(
                                    listenable: _controller,
                                    builder: (context, _) {
                                      final p =
                                          _controller.hasClients &&
                                              _controller
                                                  .position
                                                  .hasContentDimensions
                                          ? (_controller.page ?? 0).clamp(
                                              0.0,
                                              1.0,
                                            )
                                          : 0.0;
                                      final t = Curves.easeInOut.transform(p);
                                      return RoundGlassAction(
                                        icon: RoundGlyph.skip,
                                        label: tr(context, '跳过'),
                                        onPressed: _skip,
                                        glyphColor: Color.lerp(
                                          CupertinoColors.white,
                                          CupertinoColors.label.resolveFrom(
                                            context,
                                          ),
                                          t,
                                        ),
                                        tint: t >= 1
                                            ? null
                                            : Color.lerp(
                                                const Color(0xAA2437A8),
                                                null,
                                                t,
                                              ),
                                      );
                                    },
                                  ),
                                )
                              : CupertinoButton(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                  ),
                                  minimumSize: Size.zero,
                                  onPressed: _skip,
                                  child: Text(
                                    tr(context, '跳过'),
                                    style: TextStyle(
                                      fontSize: 17,
                                      color: first
                                          ? CupertinoColors.white
                                          : null,
                                    ).withAppWeight(context),
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  FadeTransition(
                    opacity: reveal,
                    child: Column(
                      children: [
                        _PageDots(count: _pageCount, index: _index),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
                          child: G2FilledButton(
                            label: _isLast
                                ? tr(context, '开始使用')
                                : tr(context, '继续'),
                            onPressed: _next,
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({
    required this.hero,
    required this.title,
    required this.body,
    this.card,
  });

  final Widget hero;
  final String title;
  final String body;
  final Widget? card;

  @override
  Widget build(BuildContext context) {
    final label = headingInk(context);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 26),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  hero,
                  const SizedBox(height: 32),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 30,
                      height: 1.15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.6,
                      color: label,
                    ).withAppWeight(context),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    body,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16.5,
                      height: 1.45,
                      color: secondary,
                    ).withAppWeight(context),
                  ),
                  if (card != null) ...[const SizedBox(height: 28), card!],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HeroIcon extends StatelessWidget {
  const _HeroIcon({required this.icon, required this.colors, this.size = 112});

  final IconData icon;
  final List<Color> colors;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: ShapeDecoration(
        shape: G2RoundedRectangleBorder(radius: size * 0.27),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        shadows: [
          BoxShadow(
            color: colors.first.withValues(alpha: 0.30),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Center(
        child: AppIcon(icon, size: size * 0.48, color: CupertinoColors.white),
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final activeColor = CupertinoColors.activeBlue.resolveFrom(context);
    final inactiveColor = CupertinoColors.inactiveGray
        .resolveFrom(context)
        .withValues(alpha: 0.45);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final active = i == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 22 : 7,
          height: 7,
          decoration: ShapeDecoration(
            color: active ? activeColor : inactiveColor,
            shape: const G2RoundedRectangleBorder(radius: 4),
          ),
        );
      }),
    );
  }
}

class _InsetCard extends StatelessWidget {
  const _InsetCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final cardColor = CardCorners.isModern(context)
        ? panelBackground(context)
        : CupertinoColors.secondarySystemBackground.resolveFrom(context);
    final separator = CupertinoColors.separator.resolveFrom(context);
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        rows.add(
          Container(
            height: 0.5,
            margin: const EdgeInsets.only(left: 56),
            color: separator.withValues(alpha: 0.4),
          ),
        );
      }
      rows.add(children[i]);
    }
    return Container(
      width: double.infinity,
      decoration: ShapeDecoration(
        color: cardColor,
        shape: CardCorners.shape(context, classic: 16),
      ),
      child: Column(children: rows),
    );
  }
}

class _CardRow extends StatelessWidget {
  const _CardRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final label = headingInk(context);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: ShapeDecoration(
              color: CardCorners.isModern(context)
                  ? iconWell(context)
                  : iconColor,
              shape: const G2RoundedRectangleBorder(radius: 8),
            ),
            child: Center(
              child: AppIcon(
                icon,
                size: 17,
                color: CardCorners.isModern(context)
                    ? null
                    : CupertinoColors.white,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                    color: label,
                  ).withAppWeight(context),
                ),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Text(
                      subtitle!,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.3,
                        color: secondary,
                      ).withAppWeight(context),
                    ),
                  ),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: ShapeDecoration(
        color: color.withValues(alpha: 0.14),
        shape: const G2RoundedRectangleBorder(radius: 6),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ).withAppWeight(context),
      ),
    );
  }
}

class _FlowCard extends StatelessWidget {
  const _FlowCard();

  @override
  Widget build(BuildContext context) {
    return _InsetCard(
      children: [
        _CardRow(
          icon: CupertinoIcons.device_phone_portrait,
          iconColor: Color(0xFF007AFF),
          title: tr(context, '这台设备'),
          subtitle: tr(context, '主动出站，建立 WSS 加密长连接'),
        ),
        _CardRow(
          icon: CupertinoIcons.cloud,
          iconColor: Color(0xFF5856D6),
          title: tr(context, '云端中继'),
          subtitle: tr(context, '校验令牌，首次控制需本机配对'),
        ),
        _CardRow(
          icon: CupertinoIcons.sparkles,
          iconColor: Color(0xFF30B0C7),
          title: tr(context, 'AI 客户端'),
          subtitle: tr(context, '调用工具，读取状态与受控操作'),
        ),
      ],
    );
  }
}

class _TierCard extends StatelessWidget {
  const _TierCard();

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF34C759);
    const orange = Color(0xFFFF9500);
    const red = Color(0xFFFF3B30);
    return _InsetCard(
      children: [
        _CardRow(
          icon: CupertinoIcons.shield,
          iconColor: green,
          title: tr(context, '沙箱运行'),
          subtitle: tr(context, '默认模式，仅使用普通应用权限'),
          trailing: _Badge(text: tr(context, '基础'), color: green),
        ),
        _CardRow(
          icon: CupertinoIcons.chevron_left_slash_chevron_right,
          iconColor: orange,
          title: 'Shizuku · ADB',
          subtitle: tr(context, '通过 Shizuku 获得 ADB 级能力'),
          trailing: _Badge(text: tr(context, '进阶'), color: orange),
        ),
        _CardRow(
          icon: CupertinoIcons.lock_shield,
          iconColor: red,
          title: 'ROOT',
          subtitle: tr(context, '完整设备控制，按需授权'),
          trailing: _Badge(text: tr(context, '最高'), color: red),
        ),
      ],
    );
  }
}

class _ApprovalCard extends StatelessWidget {
  const _ApprovalCard();

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF34C759);
    const blue = Color(0xFF007AFF);
    const orange = Color(0xFFFF9500);
    const red = Color(0xFFFF3B30);
    return _InsetCard(
      children: [
        _CardRow(
          icon: CupertinoIcons.eye,
          iconColor: green,
          title: tr(context, '只读请求'),
          trailing: _Badge(text: tr(context, '静默执行'), color: green),
        ),
        _CardRow(
          icon: CupertinoIcons.pencil,
          iconColor: blue,
          title: tr(context, '写入操作'),
          trailing: _Badge(text: tr(context, '通知提醒'), color: blue),
        ),
        _CardRow(
          icon: CupertinoIcons.trash,
          iconColor: orange,
          title: tr(context, '删除操作'),
          trailing: _Badge(text: tr(context, '需要确认'), color: orange),
        ),
        _CardRow(
          icon: CupertinoIcons.exclamationmark_triangle,
          iconColor: red,
          title: tr(context, '高危操作'),
          trailing: _Badge(text: tr(context, '需要确认'), color: red),
        ),
      ],
    );
  }
}
