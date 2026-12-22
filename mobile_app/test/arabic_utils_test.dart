import 'package:flutter_test/flutter_test.dart';
import 'package:ward_app/core/arabic_utils.dart';

void main() {
  group('Arabic utilities', () {
    test('normalizes diacritics and alef variants for search', () {
      expect(normalizeArabic('أَذْكَارُ الصَّبَاحِ'), 'اذكار الصباح');
      expect(normalizeArabic('إلى الإيمان'), 'الي الايمان');
      expect(normalizeArabic('  سُبْحَانَ   الله  '), 'سبحان الله');
    });

    test('formats Arabic and western digits', () {
      expect(formatNumber(103), '١٠٣');
      expect(formatNumber(103, arabicDigits: false), '103');
    });
  });
}
