import 'widgets/type_weight.dart';
import 'widgets/palette.dart';
import 'widgets/moving_check.dart';
import 'main_shell.dart';

import 'widgets/g2_shape.dart';

import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;

import 'widgets/capsule_controls.dart';
import 'widgets/glass.dart';
import 'widgets/scroll_collapse_page.dart';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../core/app_locale.dart';
import '../core/app_theme.dart';
import 'widgets/inset_section.dart';

class ThemePage extends StatefulWidget {
  const ThemePage({super.key});

  // The warm-up and both theme variants must resolve the same cache key.
  static const previewImage = ResizeImage(
    AssetImage('assets/mistral_07'),
    width: 1800,
  );

  @override
  State<ThemePage> createState() => _ThemeState();
  static const photos = [
    ThemePage.previewImage,
    ResizeImage(AssetImage('assets/aurora_18'), width: 1800),
    ResizeImage(AssetImage('assets/metro_24'), width: 1800),
    ResizeImage(AssetImage('assets/tide_31'), width: 1800),
    ResizeImage(AssetImage('assets/ridge_42'), width: 1800),
    ResizeImage(AssetImage('assets/dusk_58'), width: 1800),
    ResizeImage(AssetImage('assets/pine_61'), width: 1800),
    ResizeImage(AssetImage('assets/sand_75'), width: 1800),
  ];
  static int get currentPhoto {
    final i = AppTheme.instance.previewPhoto;
    return i >= 0 && i < photos.length ? i : 0;
  }
}

class _ThemeState extends State<ThemePage> with SingleTickerProviderStateMixin {
  late final commit = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );
  int? pending;
  static const photos = ThemePage.photos;
  final photo = ValueNotifier<int>(ThemePage.currentPhoto);
  void nextPhoto() {
    photo.value = (photo.value + 1) % photos.length;
    AppTheme.instance.setPreviewPhoto(photo.value);
    final next = (photo.value + 1) % photos.length;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) precacheImage(photos[next], context);
    });
  }

  Future<void> selectMaterial(int i) async {
    setState(() => pending = i);
    if (!MediaQuery.disableAnimationsOf(context)) {
      try {
        await commit.forward(from: 0).orCancel;
      } on TickerCanceled {
        return;
      }
    }
    if (!mounted) return;
    setState(() => pending = null);
    AppTheme.instance.changeMaterial(i == 1);
  }

  @override
  void dispose() {
    photo.dispose();
    commit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final checkColor = CupertinoColors.activeBlue.resolveFrom(context);
    return ListenableBuilder(
      listenable: Listenable.merge([
        AppTheme.instance,
        AppTheme.instance.glassRevision,
      ]),
      builder: (context, _) {
        final theme = AppTheme.instance;
        final mode = theme.mode;
        Widget slider(
          String label,
          double value,
          double max,
          ValueChanged<double> change,
        ) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: (const TextStyle(fontSize: 15))
                          .withAppWeight(context),
                    ),
                  ),
                  Text(
                    max == 1
                        ? '${(value * 100).round()}%'
                        : max == 300
                        ? '${value.round()}%'
                        : value.round().toString(),
                    style: TextStyle(
                      color: checkColor,
                      fontSize: 15,
                    ).withAppWeight(context),
                  ),
                ],
              ),
              Semantics(
                label: label,
                child: CapsuleControl(
                  value: value,
                  max: max,
                  divisions: 100,
                  onChanged: change,
                  onChangeEnd: (_) => theme.saveGlass(),
                ),
              ),
            ],
          ),
        );
        return ScrollCollapsePage(
          title: tr(context, 'theme'),
          back: true,
          children: [
            SectionHeader(tr(context, 'theme_appearance')),
            _Appearance(mode: mode),
            const SizedBox(height: 22),
            lg.GlassSegmentedControl(
              key: const ValueKey('material-choice'),
              quality: theme.liquid ? glassOverride : null,
              height: 44,
              padding: const EdgeInsets.all(4),
              selectedIndex: pending ?? (theme.liquid ? 1 : 0),
              onSegmentSelected: selectMaterial,
              segments: [
                lg.GlassSegment(label: tr(context, 'theme_classic')),
                lg.GlassSegment(label: tr(context, 'theme_blur_section')),
              ],
              indicatorSettings: lensSettings,
            ),
            const SizedBox(height: 12),
            ClipPath(
              clipper: ShapeBorderClipper(
                shape: CardCorners.shape(context, classic: 22),
              ),
              child: ValueListenableBuilder<int>(
                valueListenable: photo,
                builder: (_, i, _) => _Preview(photos[i], nextPhoto),
              ),
            ),
            if (theme.liquid) ...[
              const SizedBox(height: 16),
              SectionHeader(tr(context, 'glass_level')),
              lg.GlassSegmentedControl(
                key: const ValueKey('glass-level'),
                quality: glassOverride,
                height: 44,
                padding: const EdgeInsets.all(4),
                indicatorSettings: lensSettings,
                selectedIndex: theme.glassLevel,
                onSegmentSelected: theme.setGlassLevel,
                segments: [
                  for (final k in ['glass_low', 'glass_mid', 'glass_high'])
                    lg.GlassSegment(label: tr(context, k)),
                ],
              ),
            ],
            const SizedBox(height: 12),
            InsetCard(
              children: [
                slider(
                  tr(context, 'theme_blur'),
                  theme.blur,
                  100,
                  (v) => theme.previewGlass(v, theme.alpha),
                ),
                if (theme.liquid)
                  slider(
                    tr(context, 'theme_refraction'),
                    theme.refraction,
                    1,
                    (v) => theme.previewGlass(theme.blur, theme.alpha, v),
                  ),
                slider(
                  tr(context, 'theme_alpha'),
                  theme.alpha,
                  1,
                  (v) => theme.previewGlass(theme.blur, v),
                ),
                if (theme.liquid)
                  slider(
                    tr(context, 'tab_sat'),
                    theme.saturation * 100,
                    300,
                    (v) => theme.previewSaturation(v / 100),
                  ),
                CenteredActionRow(
                  label: tr(context, 'theme_restore'),
                  color: checkColor,
                  onTap: () {
                    if (theme.liquid) {
                      theme.setGlassLevel(1);
                      theme.previewSaturation(1.5);
                      theme.previewGlass(14, .32, .68);
                    } else {
                      theme.previewGlass(24, .72);
                    }
                    theme.saveGlass();
                  },
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (theme.liquid)
              Text(
                tr(context, 'theme_note'),
                style: TextStyle(
                  fontSize: 13,
                  color: CupertinoColors.secondaryLabel.resolveFrom(context),
                ).withAppWeight(context),
              ),
            const SizedBox(height: 22),
            SectionHeader(tr(context, 'font_weight')),
            InsetCard(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              tr(context, 'font_weight'),
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight(theme.fontWeight),
                              ),
                            ),
                          ),
                          Text(
                            '${theme.fontWeight}',
                            style: TextStyle(color: checkColor)
                                .withAppWeight(context),
                          ),
                        ],
                      ),
                      Semantics(
                        label: tr(context, 'font_weight'),
                        value: '${theme.fontWeight}',
                        child: CapsuleControl(
                          key: const ValueKey('weight-slider'),
                          value: (theme.fontWeight - 300).toDouble(),
                          max: 400,
                          divisions: null,
                          onChanged: theme.previewWeight,
                          onChangeEnd: (value) {
                            theme.previewWeight(value);
                            theme.saveWeight();
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            SectionHeader(tr(context, 'tab_motion')),
            MovingCheck(
              count: 2,
              selected: theme.scrollTabs ? 1 : 0,
              markKey: const ValueKey('tab-motion-check'),
              builder: (check) => InsetCard(
                children: [
                  for (int i = 0; i < 2; i++)
                    SettingRow(
                      title: tr(context, i == 0 ? 'tab_fade' : 'tab_scroll'),
                      trailing: check(i),
                      showChevron: false,
                      onTap: () => theme.setScrollTabs(i == 1),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            SectionHeader(tr(context, 'theme_back')),
            InsetCard(
              children: [
                SettingRow(
                  icon: CupertinoIcons.chevron_left,
                  title: tr(context, 'theme_system_back'),
                  showChevron: false,
                  subtitle: theme.systemBack
                      ? tr(context, 'theme_system_back_on')
                      : tr(context, 'theme_system_back_off'),
                  trailing: CapsuleControl(
                    toggle: true,
                    value: theme.systemBack ? 1 : 0,
                    max: 1,
                    divisions: 1,
                    onChanged: (v) => theme.setSystemBack(v == 1),
                    onChangeEnd: (_) {},
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            SectionHeader(tr(context, 'theme_badge_section')),
            InsetCard(
              children: [
                SettingRow(
                  icon: CupertinoIcons.bell,
                  iconColor: const Color(0xFFFF3B30),
                  title: tr(context, 'theme_tab_badge'),
                  showChevron: false,
                  subtitle: tr(context, 'theme_tab_badge_desc'),
                  trailing: CapsuleControl(
                    toggle: true,
                    value: theme.approvalBadge ? 1 : 0,
                    max: 1,
                    divisions: 1,
                    onChanged: (v) => theme.setApprovalBadge(v == 1),
                    onChangeEnd: (_) {},
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _Preview extends StatefulWidget {
  const _Preview(this.photo, this.next);
  final ImageProvider photo;
  final VoidCallback next;
  @override
  State<_Preview> createState() => _PreviewState();
}

class _PreviewState extends State<_Preview> {
  int index = 0;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 170,
    child: Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          key: const ValueKey('cycle-photo'),
          behavior: HitTestBehavior.opaque,
          onTap: widget.next,
          child: RepaintBoundary(
            child: Image(
              image: widget.photo,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.medium,
              gaplessPlayback: true,
              excludeFromSemantics: true,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: ListenableBuilder(
            listenable: Listenable.merge([
              AppTheme.instance,
              AppTheme.instance.glassRevision,
            ]),
            builder: (context, _) {
              final modern = AppTheme.instance.liquid;

              final glyph = Icon(
                CupertinoIcons.search,
                size: 25,
                color: headingInk(context),
              );
              return Row(
                children: [
                  Expanded(
                    child: AppTabStrip(
                      index: index,
                      previewSearch: modern,
                      select: (v) => setState(() => index = v),
                      duration: const Duration(milliseconds: 240),
                      showApprovalBadge: AppTheme.instance.approvalBadge,
                    ),
                  ),
                  if (!modern) const SizedBox(width: 10),
                  if (!modern)
                    GestureDetector(
                      onTap: () {},
                      onLongPressStart: (_) {},
                      onVerticalDragStart: (_) {},
                      onHorizontalDragStart: (_) {},
                      child: Glass(
                        capsule: true,
                        child: SizedBox.square(dimension: 58, child: glyph),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    ),
  );
}

class _Appearance extends StatefulWidget {
  const _Appearance({required this.mode});
  final String mode;
  @override
  State<_Appearance> createState() => _AppearanceState();
}

class _AppearanceState extends State<_Appearance> {
  static const modes = ['system', 'light', 'dark'];
  static const icons = [
    CupertinoIcons.circle_lefthalf_fill,
    CupertinoIcons.sun_max,
    CupertinoIcons.moon,
  ];
  @override
  Widget build(BuildContext context) => MovingCheck(
    count: 3,
    selected: modes.indexOf(widget.mode),
    markKey: const ValueKey('appearance-check'),
    builder: (check) => InsetCard(
      children: [
        for (int i = 0; i < modes.length; i++)
          SettingRow(
            icon: icons[i],
            title: tr(context, 'theme_${modes[i]}'),
            subtitle: tr(context, 'theme_${modes[i]}_desc'),
            trailing: check(i),
            showChevron: false,
            onTap: () => AppTheme.instance.setMode(modes[i]),
          ),
      ],
    ),
  );
}
