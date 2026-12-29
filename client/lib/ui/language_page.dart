import 'widgets/type_weight.dart';
import 'widgets/moving_check.dart';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../core/app_locale.dart';
import 'widgets/inset_section.dart';
import 'widgets/scroll_collapse_page.dart';

class LanguagePage extends StatelessWidget {
  const LanguagePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppLocale.instance,
      builder: (context, _) {
        final locale = AppLocale.instance;

        Widget flag(String emoji) => Text(
          emoji,
          style: (const TextStyle(
            fontSize: 24,
            height: 1.1,
          )).withAppWeight(context),
        );
        return ScrollCollapsePage(
          title: tr(context, 'language'),
          back: true,
          children: [
            MovingCheck(
              count: kAppLanguages.length + 1,
              selected: locale.isFollowingSystem
                  ? 0
                  : 1 + kAppLanguages.indexWhere((l) => l.code == locale.code),
              builder: (check) => InsetCard(
                children: [
                  SettingRow(
                    icon: CupertinoIcons.gear,
                    iconColor: const Color(0xFF8E8E93),
                    title: tr(context, 'follow_system'),
                    subtitle: locale.currentLanguage.nativeName,
                    trailing: check(0),
                    showChevron: false,
                    onTap: () => locale.setLanguage('system'),
                  ),
                  for (final lang in kAppLanguages)
                    SettingRow(
                      leading: flag(lang.flag),
                      title: lang.nativeName,
                      subtitle: lang.englishName,
                      trailing: check(kAppLanguages.indexOf(lang) + 1),
                      showChevron: false,
                      onTap: () => locale.setLanguage(lang.code),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              tr(context, 'language_note'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.5,
                color: CupertinoColors.secondaryLabel.resolveFrom(context),
              ).withAppWeight(context),
            ),
          ],
        );
      },
    );
  }
}
