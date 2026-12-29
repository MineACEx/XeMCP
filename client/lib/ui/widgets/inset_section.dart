import 'type_weight.dart';
import 'app_icon.dart';
import 'palette.dart';

import 'package:cupertino_ui/cupertino_ui.dart';

import 'g2_shape.dart';

double _sectionInset(BuildContext context) =>
    CardCorners.isModern(context) ? 18 : 4;

class SectionNote extends StatelessWidget {
  const SectionNote(this.text, {super.key, this.bottom = 0});
  final String text;
  final double bottom;
  @override
  Widget build(BuildContext context) {
    final inset = _sectionInset(context);
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(inset, 7, inset, bottom),
      child: Text(
        text,
        textAlign: TextAlign.start,
        style: TextStyle(
          fontSize: 13,
          height: 1.35,
          color: CupertinoColors.secondaryLabel.resolveFrom(context),
        ).withAppWeight(context),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: _sectionInset(context),
        bottom: 7,
      ),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: CupertinoColors.secondaryLabel.resolveFrom(context),
        ).withAppWeight(context),
      ),
    );
  }
}

class _SingleSetting extends InheritedWidget {
  const _SingleSetting({required super.child});
  @override
  bool updateShouldNotify(_SingleSetting oldWidget) => false;
}

class InsetCard extends StatelessWidget {
  const InsetCard({super.key, required this.children, this.pillShape = false});
  final bool pillShape;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final cardColor = panelBackground(context);
    final separator = CupertinoColors.separator.resolveFrom(context);
    // A single content panel may contain paragraphs or custom layouts.
    // Restrict semicircular ends to actual one-row cards.
    final pill =
        (pillShape || CardCorners.isModern(context)) &&
        children.length == 1 &&
        (children.single is SettingRow ||
            children.single is CenteredActionRow ||
            children.single is InfoRow);
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        final start =
            CardCorners.isModern(context) &&
                children[i] is SettingRow &&
                (children[i] as SettingRow).icon != null
            ? 62.0
            : 16.0;
        rows.add(
          Container(
            height: 0.33,
            margin: EdgeInsetsDirectional.only(start: start, end: start * .5),
            color: CardCorners.isModern(context)
                ? separator
                : separator.withValues(alpha: 0.28),
          ),
        );
      }
      rows.add(
        pill && children[i] is SettingRow
            ? _SingleSetting(child: children[i])
            : children[i],
      );
    }
    final card = Container(
      width: double.infinity,
      decoration: ShapeDecoration(
        color: cardColor,
        shape: pill ? const SmoothCapsule() : CardCorners.shape(context),
      ),
      child: Column(children: rows),
    );
    if (!pill || children.single is! SettingRow) return card;
    final note = (children.single as SettingRow).subtitle;
    if (note == null || note.trim().isEmpty) return card;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [card, SectionNote(note)],
    );
  }
}

class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    required this.label,
    required this.value,
    this.mono = false,
    this.fullValue = false,
    this.boldLabel = false,
    this.bold = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool mono, bold, boldLabel, fullValue;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: (bold || boldLabel) ? FontWeight.bold : null,
                color: CupertinoColors.label.resolveFrom(context),
              ).withAppWeight(context),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: fullValue ? null : 2,
              textDirection: fullValue ? TextDirection.ltr : null,
              overflow: fullValue
                  ? TextOverflow.visible
                  : TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: mono ? 12 : 15,
                fontWeight: bold ? FontWeight.bold : null,
                height: 1.3,
                color: valueColor ?? secondary,
                fontFamily: mono ? 'monospace' : null,
                fontFamilyFallback: mono ? const ['RobotoMono', 'Menlo'] : null,
              ).withAppWeight(context),
            ),
          ),
        ],
      ),
    );
  }
}

class TierBadge extends StatelessWidget {
  const TierBadge({super.key, required this.text, required this.color});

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

class SettingRow extends StatelessWidget {
  const SettingRow({
    super.key,
    this.icon,
    this.iconColor,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.showChevron = true,
    this.titleColor,
    this.bold = false,
  });

  final IconData? icon;
  final Color? iconColor;

  /// Custom leading widget (e.g. a flag); overrides [icon] when provided.
  final Widget? leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showChevron;
  final Color? titleColor;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final label = CupertinoColors.label.resolveFrom(context);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final tertiary = CupertinoColors.tertiaryLabel.resolveFrom(context);
    final color = iconColor ?? CupertinoColors.activeBlue.resolveFrom(context);
    final modern = CardCorners.isModern(context);
    final single =
        modern &&
        context.dependOnInheritedWidgetOfExactType<_SingleSetting>() != null;
    final concentric = single && icon != null && leading == null;
    final iconSize = modern ? 36.0 : 30.0;
    final badge = Container(
      width: iconSize,
      height: iconSize,
      decoration: ShapeDecoration(
        color: modern ? iconWell(context) : color.withValues(alpha: 0.16),
        shape: modern
            ? const CircleBorder()
            : const G2RoundedRectangleBorder(radius: 8),
      ),
      child: Center(
        child: AppIcon(icon, size: modern ? 21 : 19, color: color),
      ),
    );
    Widget row = Padding(
      padding: modern
          ? EdgeInsetsDirectional.fromSTEB(concentric ? 62 : 14, 9, 18, 9)
          : const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        children: [
          if (leading != null) ...[
            SizedBox(width: 32, height: 30, child: Center(child: leading!)),
            const SizedBox(width: 12),
          ] else if (icon != null && !concentric) ...[
            badge,
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: bold ? FontWeight.bold : FontWeight.w600,
                    color: titleColor ?? label,
                  ).withAppWeight(context),
                ),
                if (subtitle != null && !single)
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
          if (trailing == null && onTap != null && showChevron)
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: AppIcon(
                CupertinoIcons.chevron_right,
                size: 15,
                color: tertiary,
              ),
            ),
        ],
      ),
    );
    if (modern) {
      row = ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Center(heightFactor: 1, child: row),
      );
      if (concentric) {
        // The leading square tracks the measured row height, including wrapped
        // subtitles. Cap it before the icon reaches the text column.
        row = Stack(
          children: [
            row,
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              child: IgnorePointer(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 76),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Center(child: badge),
                  ),
                ),
              ),
            ),
          ],
        );
      }
    }
    if (onTap == null) return row;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: row,
    );
  }
}

class CenteredActionRow extends StatelessWidget {
  const CenteredActionRow({
    super.key,
    required this.label,
    required this.color,
    this.onTap,
    this.busy = false,
    this.trailing,
  });

  final String label;
  final Color color;
  final VoidCallback? onTap;
  final bool busy;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final child = Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Center(
        child: busy
            ? CupertinoActivityIndicator(radius: 9, color: color)
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: color,
                      ).withAppWeight(context),
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 8),
                    trailing!,
                  ],
                ],
              ),
      ),
    );
    if (onTap == null || busy) return child;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onVerticalDragStart: (_) {},
      onHorizontalDragStart: (_) {},
      child: child,
    );
  }
}

String formatDateTime(int unixSeconds) {
  final dt = DateTime.fromMillisecondsSinceEpoch(unixSeconds * 1000).toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${dt.year}-${two(dt.month)}-${two(dt.day)} ${two(dt.hour)}:${two(dt.minute)}';
}

String formatDate(int unixSeconds) {
  final dt = DateTime.fromMillisecondsSinceEpoch(unixSeconds * 1000).toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${dt.year}-${two(dt.month)}-${two(dt.day)}';
}
