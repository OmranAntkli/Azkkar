const _arabicDigits = <String>[
  '٠',
  '١',
  '٢',
  '٣',
  '٤',
  '٥',
  '٦',
  '٧',
  '٨',
  '٩',
];

String normalizeArabic(String value) {
  return value
      .toLowerCase()
      .replaceAll(
        RegExp(r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED]'),
        '',
      )
      .replaceAll('ـ', '')
      .replaceAll(RegExp('[أإآٱ]'), 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ؤ', 'و')
      .replaceAll('ئ', 'ي')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

String formatNumber(int value, {bool arabicDigits = true}) {
  final raw = value.toString();
  if (!arabicDigits) return raw;
  return raw.split('').map((digit) {
    final index = int.tryParse(digit);
    return index == null ? digit : _arabicDigits[index];
  }).join();
}

String greetingFor(DateTime dateTime) {
  final hour = dateTime.hour;
  if (hour < 5) return 'ليلة مطمئنة بذكر الله';
  if (hour < 12) return 'صباحك ذكر وطمأنينة';
  if (hour < 17) return 'يومك مبارك بإذن الله';
  return 'مساؤك سكينة ورضا';
}
