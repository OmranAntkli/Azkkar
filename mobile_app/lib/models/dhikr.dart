enum WardCategory {
  morning('morning', 'أذكار الصباح', 'ابدأ يومك بذكر الله'),
  evening('evening', 'أذكار المساء', 'اختم يومك بالسكينة'),
  sleep('sleep', 'أذكار النوم', 'طمأنينة قبل النوم'),
  travel('travel', 'أذكار السفر', 'دعاء الطريق والعودة'),
  daily('daily', 'اليوم والليلة', 'أذكار المواقف اليومية'),
  prayer('prayer', 'بعد الصلاة', 'الأذكار عقب الصلوات'),
  general('general', 'أدعية جامعة', 'دعوات من القرآن والسنة');

  const WardCategory(this.key, this.title, this.subtitle);

  final String key;
  final String title;
  final String subtitle;

  static WardCategory? fromKey(String key) {
    for (final category in values) {
      if (category.key == key) return category;
    }
    return null;
  }
}

class Dhikr {
  const Dhikr({
    required this.id,
    required this.categories,
    required this.title,
    required this.target,
    required this.text,
    required this.source,
    this.instruction,
  });

  final String id;
  final List<String> categories;
  final String title;
  final int target;
  final String text;
  final String source;
  final String? instruction;

  factory Dhikr.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final categories = json['categories'];
    final title = json['title'];
    final target = json['target'];
    final text = json['text'];
    final source = json['source'];
    final instruction = json['instruction'];

    if (id is! String || id.trim().isEmpty) {
      throw const FormatException('معرّف الذكر غير صالح.');
    }
    if (categories is! List ||
        categories.isEmpty ||
        categories.any((item) => item is! String)) {
      throw FormatException('تصنيفات الذكر $id غير صالحة.');
    }
    if (title is! String ||
        target is! int ||
        target < 1 ||
        text is! String ||
        source is! String ||
        (instruction != null && instruction is! String)) {
      throw FormatException('بيانات الذكر $id غير مكتملة.');
    }

    return Dhikr(
      id: id,
      categories: List<String>.unmodifiable(categories.cast<String>()),
      title: title,
      target: target,
      text: text,
      source: source,
      instruction: instruction as String?,
    );
  }
}
