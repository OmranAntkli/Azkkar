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

  static const List<({String title, String body})> _copies = [
    (
      title: 'وردك الصباحي',
      body: 'رضيت بالله ربًّا، وبالإسلام دينًا، وبمحمد ﷺ نبيًّا.',
    ),
    (
      title: 'لحظة حفظ وطمأنينة',
      body:
          'بسم الله الذي لا يضر مع اسمه شيء في الأرض ولا في السماء، وهو السميع العليم.',
    ),
    (title: 'بعد الصلاة', body: 'اللهم أعنّي على ذكرك، وشكرك، وحسن عبادتك.'),
    (
      title: 'دعاء من القرآن',
      body:
          '﴿لَا إِلَهَ إِلَّا أَنْتَ سُبْحَانَكَ إِنِّي كُنْتُ مِنَ الظَّالِمِينَ﴾',
    ),
    (title: 'قبل أن تنام', body: 'باسمك اللهم أموت وأحيا.'),
  ];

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

      final copy = _copies[hour % _copies.length];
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

    final copy = _copies[DateTime.now().hour % _copies.length];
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
