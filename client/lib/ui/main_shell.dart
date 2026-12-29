import 'widgets/type_weight.dart';
import 'widgets/g2_shape.dart';
import 'widgets/app_icon.dart';

import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;

import '../core/app_locale.dart';
import '../core/app_theme.dart';

import 'widgets/glass.dart';

import 'package:cupertino_ui/cupertino_ui.dart';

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
