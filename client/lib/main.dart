import 'package:cupertino_ui/cupertino_ui.dart';

import 'core/app_locale.dart';
import 'core/native_bridge.dart';
import 'ui/local_home.dart';
import 'core/app_theme.dart';
import 'ui/onboarding_screen.dart';
import 'ui/widgets/type_weight.dart';
import 'ui/widgets/g2_shape.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final theme = AppTheme.instance;
  final locale = AppLocale.instance;
  await locale.load();
  await theme.load();
  final onboarded = await NativeBridge.getPref('welcome') == 'true';
  runApp(
    ListenableBuilder(
      listenable: Listenable.merge([theme, theme.glassRevision, locale]),
      builder: (context, _) => LocaleScope(
        locale: locale,
        child: CupertinoApp(
          theme: CupertinoThemeData(
            brightness: switch (theme.mode) {
              'light' => Brightness.light,
              'dark' => Brightness.dark,
              _ => null,
            },
          ),
          builder: (context, child) => Directionality(
            textDirection: locale.isRtl ? TextDirection.rtl : TextDirection.ltr,
            child: TypeWeight(
              base: theme.fontWeight,
              child: CardCorners(liquid: theme.liquid, child: child!),
            ),
          ),
          home: onboarded ? const LocalHome() : const OnboardingScreen(),
        ),
      ),
    ),
  );
}
