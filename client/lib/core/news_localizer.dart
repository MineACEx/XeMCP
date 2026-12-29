/// Picks localized fields from a news item's `locales` map, falling back to
/// English (never Chinese for non-Chinese locales), then to the base fields.
Map<String, String> localizedNews(Map<String, dynamic> item, String code) {
  final locales = item['locales'];
  Map? pick(String c) {
    if (locales is Map) {
      final m = locales[c];
      if (m is Map) return m;
    }
    return null;
  }

  final loc = pick(code) ?? pick('en') ?? pick('zh_CN');
  String field(String key) {
    final v = loc?[key];
    if (v is String && v.isNotEmpty) return v;
    return (item[key] ?? '').toString();
  }

  final tagKey = (item['tagKey'] ?? 'announcement').toString();
  return {
    'tag': field('tag'),
    'title': field('title'),
    'summary': field('summary'),
    'body': field('body'),
    'tagKey': tagKey,
  };
}
