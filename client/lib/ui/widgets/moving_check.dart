import 'package:cupertino_ui/cupertino_ui.dart';

import 'app_icon.dart';

const selectionCurve = Cubic(.22, .76, .16, 1);
Duration selectionDuration(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : const Duration(milliseconds: 360);

class MovingCheck extends StatefulWidget {
  const MovingCheck({
    super.key,
    required this.count,
    required this.selected,
    required this.builder,
    this.markKey,
    this.mark = const AppIcon(
      CupertinoIcons.checkmark,
      size: 20,
      color: CupertinoColors.activeBlue,
    ),
  });
  final int count, selected;
  final Key? markKey;
  final Widget mark;
  final Widget Function(Widget Function(int) check) builder;
  @override
  State<MovingCheck> createState() => _MovingCheckState();
}

class _MovingCheckState extends State<MovingCheck> {
  late final anchors = List.generate(widget.count, (_) => GlobalKey());
  @override
  void didUpdateWidget(MovingCheck oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.count != oldWidget.count) {
      anchors
        ..clear()
        ..addAll(List.generate(widget.count, (_) => GlobalKey()));
      target.value = null;
    }
    if (widget.selected < 0 || widget.selected >= widget.count) {
      target.value = null;
    }
  }

  final stack = GlobalKey();
  final target = ValueNotifier<Offset?>(null);
  @override
  void dispose() {
    target.dispose();
    super.dispose();
  }

  // Measure the actual row centres so translated subtitles may wrap.
  void measure(Duration _) {
    if (!mounted || widget.selected < 0 || widget.selected >= anchors.length) {
      return;
    }
    final box = stack.currentContext?.findRenderObject() as RenderBox?;
    final row =
        anchors[widget.selected].currentContext?.findRenderObject()
            as RenderBox?;
    if (box == null || row == null || !row.hasSize) return;
    final p = row.localToGlobal(Offset.zero, ancestor: box);
    target.value = p;
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback(measure);

    return Stack(
      key: stack,
      children: [
        widget.builder(
          (i) => Semantics(
            selected: i == widget.selected,
            child: SizedBox.square(
              key: anchors[i],
              dimension: 20,
              child: i == widget.selected
                  ? ValueListenableBuilder<Offset?>(
                      valueListenable: target,
                      builder: (_, p, _) =>
                          p == null ? widget.mark : const SizedBox.shrink(),
                    )
                  : null,
            ),
          ),
        ),
        ValueListenableBuilder<Offset?>(
          valueListenable: target,
          builder: (_, position, _) => position == null
              ? const SizedBox.shrink()
              : AnimatedPositioned(
                  key: widget.markKey,
                  duration: selectionDuration(context),
                  curve: selectionCurve,
                  left: position.dx,
                  top: position.dy,
                  child: IgnorePointer(child: widget.mark),
                ),
        ),
      ],
    );
  }
}

class CheckTransition extends StatelessWidget {
  const CheckTransition({super.key, required this.child});
  final Widget? child;
  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: selectionDuration(context),
    switchInCurve: selectionCurve,
    switchOutCurve: selectionCurve.flipped,
    transitionBuilder: (child, a) => SlideTransition(
      position: Tween(begin: const Offset(0, .32), end: Offset.zero).animate(a),
      child: FadeTransition(opacity: a, child: child),
    ),
    child: child,
  );
}
