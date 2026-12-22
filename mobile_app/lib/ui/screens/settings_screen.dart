import 'package:flutter/material.dart';

import '../../core/arabic_utils.dart';
import '../../core/ward_theme.dart';
import '../../state/app_controller.dart';
import '../widgets/ward_widgets.dart';
import 'about_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({required this.controller, super.key});

  final AppController controller;

  String _formatHour(int hour) {
    final value = hour % 12 == 0 ? 12 : hour % 12;
    final period = hour < 12 ? 'ص' : 'م';
    return '${formatNumber(value, arabicDigits: controller.useArabicDigits)}:٠٠ $period';
  }

  Future<void> _toggleNotifications(BuildContext context, bool enabled) async {
    if (enabled) {
      final accepted = await showModalBottomSheet<bool>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (sheetContext) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  Icons.notifications_active_rounded,
                  size: 48,
                  color: Theme.of(sheetContext).colorScheme.primary,
                ),
                const SizedBox(height: 18),
                Text(
                  'تذكير لطيف كل ساعة',
                  textAlign: TextAlign.center,
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                const Text(
                  'سيصلك ذكر قصير وكامل كل ساعة، مع إيقاف تلقائي خلال وقت الهدوء. يمكنك تغيير الوقت أو إيقاف التذكير متى شئت.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text(
                  'وقت الهدوء الحالي: ${_formatHour(controller.quietStartHour)} — ${_formatHour(controller.quietEndHour)}',
                  textAlign: TextAlign.center,
                  style: Theme.of(sheetContext).textTheme.labelLarge?.copyWith(
                    color: Theme.of(sheetContext).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 22),
                FilledButton.icon(
                  onPressed: () => Navigator.of(sheetContext).pop(true),
                  icon: const Icon(Icons.notifications_rounded),
                  label: const Text('السماح بالتذكير'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(sheetContext).pop(false),
                  child: const Text('ليس الآن'),
                ),
              ],
            ),
          ),
        ),
      );
      if (accepted != true || !context.mounted) return;
    }

    final result = await controller.setHourlyReminders(enabled);
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    switch (result) {
      case NotificationToggleResult.enabled:
        messenger.showSnackBar(
          const SnackBar(content: Text('تم تفعيل تذكير الذكر كل ساعة')),
        );
        break;
      case NotificationToggleResult.disabled:
        messenger.showSnackBar(
          const SnackBar(content: Text('تم إيقاف تذكير الذكر')),
        );
        break;
      case NotificationToggleResult.denied:
        messenger.showSnackBar(
          SnackBar(
            content: const Text('الإشعارات متوقفة من إعدادات الهاتف'),
            action: SnackBarAction(
              label: 'الإعدادات',
              onPressed: controller.openNotificationSettings,
            ),
          ),
        );
        break;
      case NotificationToggleResult.unavailable:
        messenger.showSnackBar(
          const SnackBar(
            content: Text('تعذّر تشغيل الإشعارات الآن، حاول مرة أخرى'),
          ),
        );
        break;
    }
  }

  Future<void> _pickQuietHour(
    BuildContext context, {
    required bool start,
  }) async {
    final current = start ? controller.quietStartHour : controller.quietEndHour;
    final result = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current, minute: 0),
      helpText: start ? 'بداية وقت الهدوء' : 'نهاية وقت الهدوء',
      cancelText: 'إلغاء',
      confirmText: 'حفظ',
      hourLabelText: 'الساعة',
      minuteLabelText: 'الدقيقة',
    );
    if (result == null) return;
    await controller.setQuietHours(
      startHour: start ? result.hour : null,
      endHour: start ? null : result.hour,
    );
  }

  Future<void> _sendTestNotification(BuildContext context) async {
    final shown = await controller.showTestNotification();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          shown
              ? 'أرسلنا إشعارًا تجريبيًا الآن'
              : 'تعذّر إرسال الإشعار التجريبي',
        ),
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تصفير تقدّم اليوم؟'),
        content: const Text(
          'سيعود عدّاد كل الأذكار إلى الصفر، ولن تتأثر المفضلة أو الإعدادات.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('تصفير'),
          ),
        ],
      ),
    );
    if (accepted != true) return;
    await controller.resetAllProgress();
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تم تصفير تقدّم اليوم')));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 110),
        children: [
          const PageIntro(
            title: 'المزيد',
            subtitle: 'اضبط تجربة وِرد بالطريقة التي تناسبك.',
          ),
          const SizedBox(height: 24),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                SwitchListTile(
                  value: controller.hourlyRemindersEnabled,
                  onChanged: (value) => _toggleNotifications(context, value),
                  secondary: Icon(
                    controller.hourlyRemindersEnabled
                        ? Icons.notifications_active_rounded
                        : Icons.notifications_none_rounded,
                    color: controller.hourlyRemindersEnabled
                        ? scheme.primary
                        : null,
                  ),
                  title: const Text('ذكّرني كل ساعة'),
                  subtitle: Text(
                    controller.hourlyRemindersEnabled
                        ? 'مفعّل خارج ساعات الهدوء'
                        : 'ذكر قصير وكامل خلال يومك',
                  ),
                ),
                if (controller.notificationPermissionDenied) ...[
                  Divider(
                    height: 1,
                    indent: 20,
                    endIndent: 20,
                    color: scheme.outlineVariant,
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.info_outline_rounded,
                      color: scheme.error,
                    ),
                    title: const Text('الإشعارات متوقفة من إعدادات الهاتف'),
                    trailing: TextButton(
                      onPressed: controller.openNotificationSettings,
                      child: const Text('فتح الإعدادات'),
                    ),
                  ),
                ],
                if (controller.hourlyRemindersEnabled) ...[
                  Divider(
                    height: 1,
                    indent: 20,
                    endIndent: 20,
                    color: scheme.outlineVariant,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.bedtime_outlined,
                              size: 20,
                              color: scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Text(
                                'ساعات الهدوء',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () =>
                                    _pickQuietHour(context, start: true),
                                child: Text(
                                  'من ${_formatHour(controller.quietStartHour)}',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () =>
                                    _pickQuietHour(context, start: false),
                                child: Text(
                                  'إلى ${_formatHour(controller.quietEndHour)}',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SwitchListTile(
                    value: controller.notificationVibration,
                    onChanged: controller.setNotificationVibration,
                    secondary: const Icon(Icons.vibration_rounded),
                    title: const Text('اهتزاز الإشعار'),
                    subtitle: const Text('اهتزاز خفيف مع التذكير'),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                    child: FilledButton.tonalIcon(
                      onPressed: () => _sendTestNotification(context),
                      icon: const Icon(Icons.send_rounded),
                      label: const Text('إرسال إشعار تجريبي'),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          _SettingsCard(
            title: 'المظهر',
            icon: Icons.palette_outlined,
            child: SegmentedButton<WardThemePreference>(
              segments: [
                for (final value in WardThemePreference.values)
                  ButtonSegment(value: value, label: Text(value.label)),
              ],
              selected: {controller.themePreference},
              showSelectedIcon: false,
              onSelectionChanged: (value) {
                controller.setThemePreference(value.first);
              },
            ),
          ),
          const SizedBox(height: 14),
          _SettingsCard(
            title: 'حجم النص',
            icon: Icons.text_fields_rounded,
            child: Column(
              children: [
                Row(
                  children: [
                    Text('أ', style: Theme.of(context).textTheme.bodySmall),
                    Expanded(
                      child: Slider(
                        value: controller.fontScale,
                        min: 0.9,
                        max: 1.3,
                        divisions: 4,
                        onChanged: controller.setFontScale,
                      ),
                    ),
                    Text('أ', style: Theme.of(context).textTheme.titleLarge),
                  ],
                ),
                Text(
                  'بسم الله الرحمن الرحيم',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontFamily: 'Amiri',
                    fontSize: 24,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  value: controller.hapticsEnabled,
                  onChanged: controller.setHaptics,
                  secondary: const Icon(Icons.vibration_rounded),
                  title: const Text('اهتزاز العدّاد'),
                  subtitle: const Text('تنبيه لمسي خفيف عند كل تكرار'),
                ),
                Divider(
                  height: 1,
                  indent: 20,
                  endIndent: 20,
                  color: scheme.outlineVariant,
                ),
                SwitchListTile(
                  value: controller.useArabicDigits,
                  onChanged: controller.setArabicDigits,
                  secondary: const Icon(Icons.pin_rounded),
                  title: const Text('الأرقام العربية'),
                  subtitle: const Text('عرض ١ ٢ ٣ بدلًا من 1 2 3'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: ListTile(
              minTileHeight: 72,
              leading: Icon(Icons.restart_alt_rounded, color: scheme.error),
              title: Text(
                'تصفير تقدّم اليوم',
                style: TextStyle(color: scheme.error),
              ),
              subtitle: const Text('لا يؤثر في المفضلة'),
              trailing: const Icon(Icons.arrow_back_ios_new_rounded, size: 16),
              onTap: () => _confirmReset(context),
            ),
          ),
          const SizedBox(height: 28),
          const SectionTitle(title: 'حول وِرد'),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              minTileHeight: 78,
              leading: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(15),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.person_outline_rounded,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              title: const Text('من نحن'),
              subtitle: const Text('تعرّف إلى صاحب فكرة وِرد ورسالته'),
              trailing: const Icon(Icons.arrow_back_ios_new_rounded, size: 16),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: scheme.primary,
                          borderRadius: BorderRadius.circular(17),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'و',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                fontFamily: 'Amiri',
                                color: scheme.onPrimary,
                              ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'وِرد',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Text(
                              'الإصدار ١٫٢٫٠',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'يضم التطبيق ٧٧ ذكرًا ودعاءً مع عدد التكرار والمصدر، ويعمل كاملًا دون اتصال بالإنترنت.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'رُوجعت النصوص بالرجوع إلى حصن المسلم وأبواب الأذكار في الدرر السنية.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 26),
          Center(
            child: Text(
              'صُنع بمحبة للذاكرين ♡',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 22),
                const SizedBox(width: 10),
                Text(title, style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 18),
            child,
          ],
        ),
      ),
    );
  }
}
