import 'glass.dart';
import 'palette.dart';

import 'package:cupertino_ui/cupertino_ui.dart';

import 'g2_shape.dart';

class PressScale extends StatefulWidget {
  const PressScale({super.key, required this.child, required this.onPressed});
  final Widget child;
  final VoidCallback onPressed;
  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool down = false;
  void press(bool value) {
    if (mounted && down != value) setState(() => down = value);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Listener(
      onPointerDown: (_) => press(true),
      onPointerUp: (_) => press(false),
      onPointerCancel: (_) => press(false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapCancel: () => press(false),
        onTap: widget.onPressed,
        child: AnimatedScale(
          scale: down ? 0.968 : 1,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : Duration(milliseconds: down ? 95 : 185),
          curve: Curves.easeOutCubic,
          child: widget.child,
        ),
      ),
    ),
  );
}

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.frosted = false,
    this.width = 360,
  });
  final bool frosted;
  final double width;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    if (frosted) {
      return ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width),
        child: Glass(
          radius: 28,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: child,
          ),
        ),
      );
    }
    return Container(
      constraints: BoxConstraints(maxWidth: width),
      width: double.infinity,
      decoration: ShapeDecoration(
        color: panelBackground(context),
        shape: const G2RoundedRectangleBorder(radius: 28),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: child,
      ),
    );
  }
}
