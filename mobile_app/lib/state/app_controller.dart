import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/arabic_utils.dart';
import '../core/ward_theme.dart';
import '../data/adhkar_repository.dart';
import '../models/dhikr.dart';
import '../services/notification_service.dart';

enum NotificationToggleResult { enabled, disabled, denied, unavailable }

class AppController extends ChangeNotifier {
  AppController._({
    required this.items,
    this.notifications,
    this._preferences,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const _favoritesKey = 'ward_app_favorites_v1';
  static const _countsKey = 'ward_app_counts_v1';
  static const _themeKey = 'ward_app_theme_v1';
  static const _fontScaleKey = 'ward_app_font_scale_v1';
  static const _hapticsKey = 'ward_app_haptics_v1';
  static const _arabicDigitsKey = 'ward_app_arabic_digits_v1';
  static const _progressDateKey = 'ward_app_progress_date_v1';
  static const _hourlyRemindersKey = 'ward_app_hourly_reminders_v1';
  static const _quietStartKey = 'ward_app_quiet_start_v1';
  static const _quietEndKey = 'ward_app_quiet_end_v1';
  static const _notificationVibrationKey = 'ward_app_notification_vibration_v1';
  static const _tasbeehPhraseKey = 'ward_app_tasbeeh_phrase_v1';
  static const _tasbeehCountKey = 'ward_app_tasbeeh_count_v1';
  static const _tasbeehGoalKey = 'ward_app_tasbeeh_goal_v1';
  static const _welcomeSeenKey = 'ward_app_welcome_seen_v1';

  static const tasbeehPhrases = <String>[
    'سبحان الله',
    'الحمد لله',
    'الله أكبر',
    'لا إله إلا الله',
    'أستغفر الله',
  ];

  static const _quickWardIds = <String>[
    'me-05',
    'me-06',
    'me-07',
    'g-01',
    'g-02',
  ];

  final List<Dhikr> items;
  final SharedPreferencesAsync? _preferences;
  final NotificationService? notifications;
  final DateTime Function() _clock;
  final Set<String> _favorites = <String>{};
  final Map<String, int> _counts = <String, int>{};

  WardThemePreference themePreference = WardThemePreference.system;
  double fontScale = 1;
  bool hapticsEnabled = true;
  bool useArabicDigits = true;
  bool hourlyRemindersEnabled = false;
  bool notificationVibration = true;
  bool notificationPermissionDenied = false;
  int quietStartHour = 22;
  int quietEndHour = 7;
  String tasbeehPhrase = tasbeehPhrases.first;
  int tasbeehCount = 0;
  int tasbeehGoal = 33;
  bool hasSeenWelcome = false;

  static Future<AppController> bootstrap() async {
    final repository = const AdhkarRepository();
    final items = await repository.load();
    final notifications = NotificationService();
    await notifications.initialize();
    final controller = AppController._(
      items: items,
      preferences: SharedPreferencesAsync(),
      notifications: notifications,
    );
    await controller._restore();
    return controller;
  }

  @visibleForTesting
  static Future<AppController> preview({bool hasSeenWelcome = true}) async {
    final items = await const AdhkarRepository().load();
    final controller = AppController._(
      items: items,
      clock: () => DateTime(2026, 1, 1, 9),
    );
    controller.hasSeenWelcome = hasSeenWelcome;
    return controller;
  }

  DateTime get currentTime => _clock();

  List<Dhikr> itemsFor(WardCategory category) => List<Dhikr>.unmodifiable(
    items.where((item) => item.categories.contains(category.key)),
  );

  List<Dhikr> get favoriteItems => List<Dhikr>.unmodifiable(
    items.where((item) => _favorites.contains(item.id)),
  );

  List<Dhikr> get quickWardItems => List<Dhikr>.unmodifiable(
    _quickWardIds.map((id) => items.firstWhere((item) => item.id == id)),
  );

  Dhikr get featuredDhikr {
    final now = currentTime;
    return items[(now.year + now.month + now.day) % items.length];
  }

  bool isFavorite(Dhikr item) => _favorites.contains(item.id);

  int countFor(Dhikr item) => (_counts[item.id] ?? 0).clamp(0, item.target);

  bool isCompleted(Dhikr item) => countFor(item) >= item.target;

  double repetitionProgress(Dhikr item) => countFor(item) / item.target;

  double completionFor(Iterable<Dhikr> source) {
    final list = source.toList(growable: false);
    if (list.isEmpty) return 0;
    final completed = list.where(isCompleted).length;
    return completed / list.length;
  }

  int completedCount(Iterable<Dhikr> source) =>
      source.where(isCompleted).length;

  List<Dhikr> search(String query, {WardCategory? category}) {
    final normalizedQuery = normalizeArabic(query);
    final scoped = category == null ? items : itemsFor(category);
    if (normalizedQuery.isEmpty) return scoped;
    return List<Dhikr>.unmodifiable(
      scoped.where((item) {
        final haystack = normalizeArabic(
          '${item.title} ${item.text} ${item.source} ${item.instruction ?? ''}',
        );
        return haystack.contains(normalizedQuery);
      }),
    );
  }

  void increment(Dhikr item) {
    final current = countFor(item);
    if (current >= item.target) return;
    final next = current + 1;
    _counts[item.id] = next;
    notifyListeners();
    unawaited(_persistCounts());
    if (hapticsEnabled) {
      unawaited(
        next == item.target
            ? HapticFeedback.mediumImpact()
            : HapticFeedback.lightImpact(),
      );
    }
  }

  void resetDhikr(Dhikr item) {
    if (!_counts.containsKey(item.id)) return;
    _counts.remove(item.id);
    notifyListeners();
    unawaited(_persistCounts());
  }

  void toggleFavorite(Dhikr item) {
    if (!_favorites.add(item.id)) {
      _favorites.remove(item.id);
    }
    notifyListeners();
    final preferences = _preferences;
    if (preferences != null) {
      unawaited(preferences.setStringList(_favoritesKey, _favorites.toList()));
    }
  }

  void setThemePreference(WardThemePreference value) {
    if (themePreference == value) return;
    themePreference = value;
    notifyListeners();
    final preferences = _preferences;
    if (preferences != null) {
      unawaited(preferences.setString(_themeKey, value.name));
    }
  }

  void setFontScale(double value) {
    final normalized = value.clamp(0.9, 1.3).toDouble();
    if (fontScale == normalized) return;
    fontScale = normalized;
    notifyListeners();
    final preferences = _preferences;
    if (preferences != null) {
      unawaited(preferences.setDouble(_fontScaleKey, normalized));
    }
  }

  void setHaptics(bool value) {
    if (hapticsEnabled == value) return;
    hapticsEnabled = value;
    notifyListeners();
    final preferences = _preferences;
    if (preferences != null) {
      unawaited(preferences.setBool(_hapticsKey, value));
    }
  }

  void setArabicDigits(bool value) {
    if (useArabicDigits == value) return;
    useArabicDigits = value;
    notifyListeners();
    final preferences = _preferences;
    if (preferences != null) {
      unawaited(preferences.setBool(_arabicDigitsKey, value));
    }
  }

  void completeWelcome() {
    if (hasSeenWelcome) return;
    hasSeenWelcome = true;
    notifyListeners();
    final preferences = _preferences;
    if (preferences != null) {
      unawaited(preferences.setBool(_welcomeSeenKey, true));
    }
  }

  Future<NotificationToggleResult> setHourlyReminders(bool enabled) async {
    final service = notifications;
    final preferences = _preferences;
    if (service == null) return NotificationToggleResult.unavailable;

    if (!enabled) {
      await service.cancelHourlyReminders();
      hourlyRemindersEnabled = false;
      notificationPermissionDenied = false;
      notifyListeners();
      await preferences?.setBool(_hourlyRemindersKey, false);
      return NotificationToggleResult.disabled;
    }

    final granted = await service.requestPermission();
    if (!granted) {
      notificationPermissionDenied = true;
      hourlyRemindersEnabled = false;
      notifyListeners();
      await preferences?.setBool(_hourlyRemindersKey, false);
      return NotificationToggleResult.denied;
    }

    try {
      await service.scheduleHourlyReminders(
        quietStartHour: quietStartHour,
        quietEndHour: quietEndHour,
        enableVibration: notificationVibration,
      );
      hourlyRemindersEnabled = true;
      notificationPermissionDenied = false;
      notifyListeners();
      await preferences?.setBool(_hourlyRemindersKey, true);
      return NotificationToggleResult.enabled;
    } on Object {
      hourlyRemindersEnabled = false;
      notifyListeners();
      return NotificationToggleResult.unavailable;
    }
  }

  Future<void> setQuietHours({int? startHour, int? endHour}) async {
    quietStartHour = (startHour ?? quietStartHour).clamp(0, 23);
    quietEndHour = (endHour ?? quietEndHour).clamp(0, 23);
    notifyListeners();
    final preferences = _preferences;
    await Future.wait([
      if (preferences != null)
        preferences.setInt(_quietStartKey, quietStartHour),
      if (preferences != null) preferences.setInt(_quietEndKey, quietEndHour),
    ]);
    await _rescheduleReminders();
  }

  Future<void> setNotificationVibration(bool value) async {
    if (notificationVibration == value) return;
    notificationVibration = value;
    notifyListeners();
    await _preferences?.setBool(_notificationVibrationKey, value);
    await _rescheduleReminders();
  }

  Future<bool> showTestNotification() async {
    final service = notifications;
    if (service == null) return false;
    try {
      await service.showTestNotification(
        enableVibration: notificationVibration,
      );
      return true;
    } on Object {
      return false;
    }
  }

  Future<void> openNotificationSettings() async {
    await notifications?.openNotificationSettings();
  }

  void setTasbeehPhrase(String value) {
    if (!tasbeehPhrases.contains(value) || tasbeehPhrase == value) return;
    tasbeehPhrase = value;
    tasbeehCount = 0;
    notifyListeners();
    final preferences = _preferences;
    if (preferences != null) {
      unawaited(
        Future.wait([
          preferences.setString(_tasbeehPhraseKey, value),
          preferences.setInt(_tasbeehCountKey, 0),
        ]),
      );
    }
  }

  void setTasbeehGoal(int value) {
    if (!const [0, 33, 100].contains(value) || tasbeehGoal == value) return;
    tasbeehGoal = value;
    notifyListeners();
    final preferences = _preferences;
    if (preferences != null) {
      unawaited(preferences.setInt(_tasbeehGoalKey, value));
    }
  }

  void incrementTasbeeh() {
    tasbeehCount += 1;
    notifyListeners();
    final preferences = _preferences;
    if (preferences != null) {
      unawaited(preferences.setInt(_tasbeehCountKey, tasbeehCount));
    }
    if (hapticsEnabled) {
      unawaited(
        tasbeehGoal > 0 && tasbeehCount == tasbeehGoal
            ? HapticFeedback.mediumImpact()
            : HapticFeedback.lightImpact(),
      );
    }
  }

  void resetTasbeeh() {
    if (tasbeehCount == 0) return;
    tasbeehCount = 0;
    notifyListeners();
    final preferences = _preferences;
    if (preferences != null) {
      unawaited(preferences.setInt(_tasbeehCountKey, 0));
    }
  }

  Future<void> resetAllProgress() async {
    _counts.clear();
    notifyListeners();
    await _persistCounts();
  }

  Future<void> _restore() async {
    final preferences = _preferences;
    if (preferences == null) return;

    final restoredFavorites = await preferences.getStringList(_favoritesKey);
    if (restoredFavorites != null) {
      _favorites.addAll(restoredFavorites);
    }

    final themeName = await preferences.getString(_themeKey);
    themePreference = WardThemePreference.values.firstWhere(
      (value) => value.name == themeName,
      orElse: () => WardThemePreference.system,
    );
    fontScale = ((await preferences.getDouble(_fontScaleKey)) ?? 1)
        .clamp(0.9, 1.3)
        .toDouble();
    hapticsEnabled = (await preferences.getBool(_hapticsKey)) ?? true;
    useArabicDigits = (await preferences.getBool(_arabicDigitsKey)) ?? true;
    hourlyRemindersEnabled =
        (await preferences.getBool(_hourlyRemindersKey)) ?? false;
    quietStartHour = ((await preferences.getInt(_quietStartKey)) ?? 22).clamp(
      0,
      23,
    );
    quietEndHour = ((await preferences.getInt(_quietEndKey)) ?? 7).clamp(0, 23);
    notificationVibration =
        (await preferences.getBool(_notificationVibrationKey)) ?? true;
    hasSeenWelcome = (await preferences.getBool(_welcomeSeenKey)) ?? false;
    final savedTasbeehPhrase = await preferences.getString(_tasbeehPhraseKey);
    if (savedTasbeehPhrase != null &&
        tasbeehPhrases.contains(savedTasbeehPhrase)) {
      tasbeehPhrase = savedTasbeehPhrase;
    }
    tasbeehCount = ((await preferences.getInt(_tasbeehCountKey)) ?? 0).clamp(
      0,
      1000000,
    );
    final savedGoal = (await preferences.getInt(_tasbeehGoalKey)) ?? 33;
    tasbeehGoal = const [0, 33, 100].contains(savedGoal) ? savedGoal : 33;

    final today = _dateKey(currentTime);
    final savedDate = await preferences.getString(_progressDateKey);
    if (savedDate == today) {
      final rawCounts = await preferences.getString(_countsKey);
      if (rawCounts != null) {
        try {
          final decoded = jsonDecode(rawCounts);
          if (decoded is Map<String, dynamic>) {
            for (final entry in decoded.entries) {
              if (entry.value is int) _counts[entry.key] = entry.value as int;
            }
          }
        } on FormatException {
          _counts.clear();
        }
      }
    } else {
      await preferences.setString(_progressDateKey, today);
      await preferences.remove(_countsKey);
    }

    await _rescheduleReminders();
  }

  Future<void> _rescheduleReminders() async {
    final service = notifications;
    if (!hourlyRemindersEnabled || service == null) return;
    try {
      await service.scheduleHourlyReminders(
        quietStartHour: quietStartHour,
        quietEndHour: quietEndHour,
        enableVibration: notificationVibration,
      );
    } on Object {
      // Keep the saved preference; the app can retry on the next launch.
    }
  }

  Future<void> _persistCounts() async {
    final preferences = _preferences;
    if (preferences == null) return;
    await preferences.setString(_countsKey, jsonEncode(_counts));
    await preferences.setString(_progressDateKey, _dateKey(currentTime));
  }

  String _dateKey(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';
}
