import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Owns the app's local notification channel and its reserved notification IDs.
///
/// Hourly reminders are implemented as at most 24 daily repeating alarms. This
/// keeps quiet hours reliable without requesting exact-alarm permission.
class NotificationService {
  NotificationService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const int _hourlyIdBase = 2400;
  static const int _testNotificationId = 2499;

  static const List<String> _morningCopies = [
    'رضيت بالله ربًّا، وبالإسلام دينًا، وبمحمد ﷺ نبيًّا.',
    'بسم الله الذي لا يضر مع اسمه شيء في الأرض ولا في السماء، وهو السميع العليم.',
  ];

  static const List<String> _generalCopies = [
    '﴿رَبِّ زِدْنِي عِلْمًا﴾',
    'اللهم إنك عفو تحب العفو، فاعفُ عني.',
    '﴿رَبِّ ارْحَمْهُمَا كَمَا رَبَّيَانِي صَغِيرًا﴾',
    'اللهم لا سهل إلا ما جعلته سهلًا، وأنت تجعل الحَزْن إذا شئت سهلًا.',
    '﴿لَا إِلَهَ إِلَّا أَنْتَ سُبْحَانَكَ إِنِّي كُنْتُ مِنَ الظَّالِمِينَ﴾',
    'اللهم رحمتك أرجو، فلا تكلني إلى نفسي طرفة عين، وأصلح لي شأني كله، لا إله إلا أنت.',
  ];

  static const _sleepCopy = 'باسمك اللهم أموت وأحيا.';

  final FlutterLocalNotificationsPlugin _plugin;

  bool _initialized = false;

  bool get initialized => _initialized;

  bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> initialize() async {
    if (_initialized || !isSupported) return;

    tz_data.initializeTimeZones();
    try {
      final localTimezone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(localTimezone.identifier));
    } on Object {
      // timezone defaults to UTC when the native timezone is unavailable.
      // The next app launch will attempt native timezone discovery again.
    }

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('ic_stat_ward'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
        defaultPresentBadge: false,
      ),
    );

    final didInitialize = await _plugin.initialize(settings: settings);
    _initialized = didInitialize ?? true;
  }

  Future<bool> requestPermission() async {
    await _ensureInitialized();
    if (!_initialized) return false;

    if (defaultTargetPlatform == TargetPlatform.android) {
      return await _plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.requestNotificationsPermission() ??
          true;
    }

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return await _plugin
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >()
              ?.requestPermissions(alert: true, badge: false, sound: true) ??
          false;
    }

    return false;
  }

  Future<void> scheduleHourlyReminders({
    required int quietStartHour,
    required int quietEndHour,
    required bool enableVibration,
  }) async {
    _validateHour(quietStartHour, 'quietStartHour');
    _validateHour(quietEndHour, 'quietEndHour');
    await _ensureInitialized();
    if (!_initialized) return;

    await cancelHourlyReminders();
    final now = tz.TZDateTime.now(tz.local);

    for (var hour = 0; hour < 24; hour++) {
      if (_isQuietHour(hour, quietStartHour, quietEndHour)) continue;

      final copy = _copyForHour(hour);
      var next = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour);
      if (!next.isAfter(now)) {
        next = tz.TZDateTime(tz.local, now.year, now.month, now.day + 1, hour);
      }

      await _plugin.zonedSchedule(
        id: _hourlyIdBase + hour,
        title: copy.title,
        body: copy.body,
        scheduledDate: next,
        notificationDetails: _details(
          body: copy.body,
          enableVibration: enableVibration,
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: 'hourly_adhkar',
      );
    }
  }

  Future<void> cancelHourlyReminders() async {
    await _ensureInitialized();
    if (!_initialized) return;

    for (var hour = 0; hour < 24; hour++) {
      await _plugin.cancel(id: _hourlyIdBase + hour);
    }
  }

  Future<void> showTestNotification({required bool enableVibration}) async {
    await _ensureInitialized();
    if (!_initialized) return;

    final copy = _copyForHour(DateTime.now().hour);
    await _plugin.show(
      id: _testNotificationId,
      title: 'تجربة تذكير وِرد',
      body: copy.body,
      notificationDetails: _details(
        body: copy.body,
        enableVibration: enableVibration,
      ),
      payload: 'test_adhkar',
    );
  }

  Future<void> openNotificationSettings() async {
    await _ensureInitialized();
    if (!_initialized) return;
    await _plugin.openAppNotificationSettings();
  }

  ({String title, String body}) _copyForHour(int hour) {
    if (hour >= 5 && hour < 10) {
      return (
        title: 'وردك الصباحي',
        body: _morningCopies[hour % _morningCopies.length],
      );
    }
    if (hour >= 21 || hour < 5) {
      return (title: 'قبل أن تنام', body: _sleepCopy);
    }
    return (
      title: 'حان وقت وردك',
      body: _generalCopies[hour % _generalCopies.length],
    );
  }

  Future<void> _ensureInitialized() async {
    if (!_initialized) await initialize();
  }

  NotificationDetails _details({
    required String body,
    required bool enableVibration,
  }) {
    final channelId = enableVibration
        ? 'ward_hourly_vibrate_v1'
        : 'ward_hourly_gentle_v1';
    final channelName = enableVibration
        ? 'تذكير الذكر مع اهتزاز'
        : 'تذكير الذكر الهادئ';

    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: 'تذكير لطيف بذكر كامل خارج ساعات الهدوء',
        icon: 'ic_stat_ward',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        playSound: false,
        enableVibration: enableVibration,
        channelShowBadge: false,
        styleInformation: BigTextStyleInformation(body),
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: false,
        presentSound: enableVibration,
      ),
    );
  }

  bool _isQuietHour(int hour, int quietStartHour, int quietEndHour) {
    if (quietStartHour == quietEndHour) return false;
    if (quietStartHour < quietEndHour) {
      return hour >= quietStartHour && hour < quietEndHour;
    }
    return hour >= quietStartHour || hour < quietEndHour;
  }

  void _validateHour(int hour, String name) {
    if (hour < 0 || hour > 23) {
      throw RangeError.range(hour, 0, 23, name);
    }
  }
}
