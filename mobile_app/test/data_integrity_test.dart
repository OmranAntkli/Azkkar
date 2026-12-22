import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ward_app/models/dhikr.dart';

void main() {
  test('adhkar asset preserves all reviewed records', () async {
    final raw = await File('assets/data/adhkar.json').readAsString();
    final document = jsonDecode(raw) as Map<String, dynamic>;
    final rawItems = document['items'] as List<dynamic>;
    final items = rawItems
        .map((item) => Dhikr.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);

    expect(document['schemaVersion'], 1);
    expect(document['locale'], 'ar');
    expect(items, hasLength(77));
    expect(items.map((item) => item.id).toSet(), hasLength(77));
    expect(items.every((item) => item.target > 0), isTrue);
    expect(items.every((item) => item.text.trim().isNotEmpty), isTrue);
    expect(items.every((item) => item.source.trim().isNotEmpty), isTrue);

    const expectedCounts = <String, int>{
      'morning': 14,
      'evening': 14,
      'sleep': 15,
      'travel': 10,
      'daily': 12,
      'prayer': 9,
      'general': 13,
    };
    for (final entry in expectedCounts.entries) {
      expect(
        items.where((item) => item.categories.contains(entry.key)),
        hasLength(entry.value),
        reason: 'Category ${entry.key} changed unexpectedly.',
      );
    }
  });
}
