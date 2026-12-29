import 'package:flutter_test/flutter_test.dart';
import 'package:xe_mcp/core/locale_extra.dart';
import 'package:xe_mcp/core/app_locale.dart';

void main() {
  test('localized screens include each label and retain placeholders', () {
    final en = extraTranslations['en']!;
    List<String> args(String value) =>
        RegExp(r'{\w+}').allMatches(value).map((m) => m[0]!).toList()..sort();
    for (final language in kAppLanguages) {
      final strings = extraTranslations[language.code]!;
      for (final entry in en.entries) {
        final text = strings[entry.key];
        expect(text, isNotNull, reason: '${language.code} ${entry.key}');
        expect(
          args(text!),
          args(entry.value),
          reason: '${language.code} ${entry.key}',
        );
      }
    }
  });
}
