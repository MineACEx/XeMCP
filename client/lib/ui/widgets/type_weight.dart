import 'package:cupertino_ui/cupertino_ui.dart';

class TypeWeight extends InheritedWidget {
  const TypeWeight({super.key, required this.base, required super.child});
  final int base;
  @override
  bool updateShouldNotify(TypeWeight oldWidget) => oldWidget.base != base;
}

FontWeight appWeight(BuildContext context, FontWeight normal) {
  final value =
      context.dependOnInheritedWidgetOfExactType<TypeWeight>()?.base ?? 400;
  return FontWeight((normal.value + value - 400).clamp(100, 900));
}

extension AppWeight on TextStyle {
  TextStyle withAppWeight(BuildContext context) {
    final adjusted = appWeight(context, fontWeight ?? FontWeight.normal);
    if (adjusted == (fontWeight ?? FontWeight.normal)) return this;
    return copyWith(fontWeight: adjusted);
  }
}
