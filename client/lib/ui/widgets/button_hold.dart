import 'package:cupertino_ui/cupertino_ui.dart';

/// Win drag gestures before the surrounding Scrollable without stealing taps.
/// The gesture arena releases on pointer up or cancellation.
class ButtonHold extends StatelessWidget {
  const ButtonHold({super.key, required this.child, required this.enabled});
  final Widget child;
  final bool enabled;
  @override
  Widget build(BuildContext context) => GestureDetector(
    excludeFromSemantics: true,
    behavior: HitTestBehavior.deferToChild,
    onVerticalDragStart: enabled ? (_) {} : null,
    onHorizontalDragStart: enabled ? (_) {} : null,
    child: child,
  );
}
