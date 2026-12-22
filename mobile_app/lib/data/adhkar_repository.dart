import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/dhikr.dart';

class AdhkarRepository {
  const AdhkarRepository();

  Future<List<Dhikr>> load() async {
    final raw = await rootBundle.loadString('assets/data/adhkar.json');
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic> || decoded['schemaVersion'] != 1) {
      throw const FormatException('إصدار بيانات الأذكار غير مدعوم.');
    }

    final items = decoded['items'];
    if (items is! List) {
      throw const FormatException('قائمة الأذكار غير صالحة.');
    }

    final result = items
        .map((item) => Dhikr.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
    final ids = result.map((item) => item.id).toSet();
    if (ids.length != result.length) {
      throw const FormatException('توجد معرّفات أذكار مكررة.');
    }
    return List<Dhikr>.unmodifiable(result);
  }
}
