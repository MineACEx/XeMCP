import 'type_weight.dart';
import '../../core/app_locale.dart';

import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;

import 'g2_button.dart';
import 'g2_shape.dart';
import 'palette.dart';

import 'package:cupertino_ui/cupertino_ui.dart';

import 'glass.dart';

class ScrollCollapsePage extends StatelessWidget {
  const ScrollCollapsePage({
    super.key,
    required this.title,
    required this.children,
    this.back = false,
    this.lazy = false,
  });
  final String title;
  final List<Widget> children;
  final bool back;
  final bool lazy;

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.paddingOf(context);
    if (CardCorners.isModern(context)) {
      return _GlassPage(
        title: title,
        back: back,
        lazy: lazy,
        children: children,
      );
    }
    final header = _Title(title, insets.top, back);
    return CupertinoPageScaffold(
      backgroundColor: pageBackground(context),
      child: LayoutBuilder(
        builder: (context, bounds) => CustomScrollView(
          primary: false,
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            SliverPersistentHeader(pinned: true, delegate: header),
            if (lazy)
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  insets.left + 20,
                  12,
                  insets.right + 20,
                  insets.bottom + (back ? 36 : 112),
                ),
                sliver: SliverList.list(children: children),
              )
            else
              SliverToBoxAdapter(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (bounds.maxHeight - header.minExtent).clamp(
                      0.0,
                      double.infinity,
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      insets.left + 20,
                      12,
                      insets.right + 20,
                      insets.bottom + (back ? 36 : 112),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: children,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Title extends SliverPersistentHeaderDelegate {
  _Title(this.title, this.top, this.back);
  final String title;
  final double top;
  final bool back;
  @override
  double get minExtent => top + 48;
  @override
  double get maxExtent => top + (back ? 106 : 92);
  @override
  bool shouldRebuild(_Title old) =>
      title != old.title || top != old.top || back != old.back;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final t = (shrinkOffset / (maxExtent - minExtent)).clamp(0.0, 1.0);
    final p = Curves.easeInOut.transform(t);
    final inset = MediaQuery.paddingOf(context);
    return Glass(
      gaussianOnly: true,
      strength: p,
      child: Builder(
        builder: (context) => Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              left:
                  inset.left +
                  20 +
                  (back ? 32 * Curves.easeOut.transform(t) : 0),
              right: inset.right + 16,
              bottom: 0,
              height: 48 + 8 * (1 - t),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Semantics(
                  header: true,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      title,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 34 - 15 * p,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -.6 + .4 * p,
                        color: headingInk(context),
                      ).withAppWeight(context),
                    ),
                  ),
                ),
              ),
            ),
            if (back)
              Positioned(
                left: inset.left + 4,
                top: top,
                child: CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: Icon(
                    CupertinoIcons.chevron_left,
                    size: 24,
                    semanticLabel: tr(context, '返回'),
                  ),
                ),
              ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: .5,
              child: ColoredBox(
                color: CupertinoColors.separator
                    .resolveFrom(context)
                    .withValues(alpha: .25 * p),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassPage extends StatefulWidget {
  const _GlassPage({
    required this.title,
    required this.back,
    required this.lazy,
    required this.children,
  });
  final String title;
  final bool back, lazy;
  final List<Widget> children;
  @override
  State<_GlassPage> createState() => _GlassPageState();
}

// The scroll view can bounce, but the heading stays at its natural size.
class _PageTitles extends lg.GlassLargeTitleController {
  @override
  double get rawScrollOffset =>
      super.rawScrollOffset.clamp(0.0, double.infinity);
}

class _GlassPageState extends State<_GlassPage> {
  final titles = _PageTitles();
  // Scrolling beyond the collapse range does not change either overlay.
  final collapse = ValueNotifier<double>(0);
  void syncCollapse() => collapse.value = titles.collapseProgress;
  @override
  void initState() {
    super.initState();
    titles.addListener(syncCollapse);
  }

  @override
  void dispose() {
    titles.removeListener(syncCollapse);
    collapse.dispose();
    titles.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.paddingOf(context);
    final toolbar = widget.back ? 60.0 : 48.0;
    final reserved = inset.top + toolbar;
    final ink = headingInk(context);
    return CupertinoPageScaffold(
      backgroundColor: pageBackground(context),
      child: PrimaryScrollController(
        controller: titles.scrollController,
        child: LayoutBuilder(
          builder: (context, bounds) => Stack(
            fit: StackFit.expand,
            children: [
              CustomScrollView(
                controller: titles.scrollController,
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                slivers: [
                  SliverToBoxAdapter(
                    child: SizedBox(height: reserved + (widget.back ? 8 : 0)),
                  ),
                  lg.GlassLargeTitle(
                    fontWeight: appWeight(context, FontWeight.w700),
                    text: widget.title,
                    controller: titles,
                    color: ink,
                    padding: EdgeInsets.fromLTRB(
                      inset.left + 20,
                      0,
                      inset.right + 20,
                      8,
                    ),
                  ),
                  if (widget.lazy)
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        inset.left + 20,
                        12,
                        inset.right + 20,
                        inset.bottom + (widget.back ? 36 : 112),
                      ),
                      sliver: SliverList.list(children: widget.children),
                    )
                  else
                    SliverToBoxAdapter(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: (bounds.maxHeight - reserved).clamp(
                            0.0,
                            double.infinity,
                          ),
                        ),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            inset.left + 20,
                            12,
                            inset.right + 20,
                            inset.bottom + (widget.back ? 36 : 112),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: widget.children,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: reserved + 56,
                child: IgnorePointer(
                  child: ListenableBuilder(
                    listenable: collapse,
                    builder: (context, child) {
                      final t = const Interval(
                        0,
                        .95,
                        curve: Curves.easeInOut,
                      ).transform(collapse.value);
                      if (t == 0) return const SizedBox.shrink();
                      final tint =
                          CupertinoTheme.brightnessOf(context) ==
                              Brightness.dark
                          ? pageBackground(context)
                          : const Color(0xFFFFFFFF);
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          lg.ProgressiveBlur(maxSigma: 18 * t, falloff: 1.72),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  tint.withValues(alpha: .77 * t),
                                  tint.withValues(alpha: .66 * t),
                                  tint.withValues(alpha: .39 * t),
                                  tint.withValues(alpha: .16 * t),
                                  tint.withValues(alpha: .035 * t),
                                  tint.withValues(alpha: 0),
                                ],
                                stops: const [0, .15, .31, .48, .64, .76],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: lg.GlassAppBar(
                  toolbarHeight: toolbar,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  surfaceStyle: lg.GlassAppBarSurfaceStyle.transparent,
                  scrollController: titles.scrollController,
                  // Drive both directions from the same scroll position. The
                  // library's independent inline spring can outlive a reversal.
                  title: ListenableBuilder(
                    listenable: collapse,
                    builder: (context, child) {
                      final progress = collapse.value;
                      final fade = const Interval(
                        .28,
                        .94,
                        curve: Curves.easeInOut,
                      ).transform(progress);
                      return ExcludeSemantics(
                        excluding: progress < .8,
                        child: Transform.translate(
                          offset: Offset(0, 6 * (1 - fade)),
                          child: Text(
                            widget.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: ink.withValues(alpha: fade),
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ).withAppWeight(context),
                          ),
                        ),
                      );
                    },
                  ),
                  leading: widget.back
                      ? RoundGlassAction(
                          icon: RoundGlyph.back,
                          label: CupertinoLocalizations.of(context)
                              .backButtonLabel,
                          onPressed: () => Navigator.of(context).maybePop(),
                        )
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
