import 'dart:convert';

import 'native_bridge.dart';

enum Decision { allowed, denied, blocked, failed }

class LocalEntry {
  const LocalEntry(this.at, this.decision);
  final DateTime at;
  final Decision decision;
  Map<String, String> toJson() => {
    'at': at.toUtc().toIso8601String(),
    'decision': decision.name,
  };
  String get time => at.toLocal().toString().split('.').first;
  bool matches(String query, String label) =>
      '$label $time'.toLowerCase().contains(query.trim().toLowerCase());
}

class LocalHistory {
  static const key = 'local_notifications_v1';
  static const limit = 200;
  static List<LocalEntry> decode(String? data) {
    if (data == null) return [];
    try {
      final Object? list = jsonDecode(data);
      if (list is! List) return [];
      final entries = <LocalEntry>[];
      for (final item in list) {
        if (item is! Map || item['at'] is! String) continue;
        final stamp = DateTime.tryParse(item['at'] as String);
        final result = Decision.values
            .where((d) => d.name == item['decision'])
            .firstOrNull;
        if (stamp != null && result != null)
          entries.add(LocalEntry(stamp, result));
        if (entries.length == limit) break;
      }
      return entries;
    } on FormatException {
      return [];
    }
  }

  static Future<List<LocalEntry>> read() async =>
      decode(await NativeBridge.getPref(key));
  static Future<void> append(Decision result) async {
    final items = [LocalEntry(DateTime.now(), result), ...await read()];
    await NativeBridge.setPref(key, jsonEncode(items.take(limit).toList()));
  }

  static Future<void> clear() => NativeBridge.setPref(key, '[]');
}
