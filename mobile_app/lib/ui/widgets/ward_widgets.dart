import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/arabic_utils.dart';
import '../../core/ward_theme.dart';
import '../../models/dhikr.dart';
import '../../state/app_controller.dart';

class CategoryVisual {
  const CategoryVisual(this.category, this.icon, this.accent);

  final WardCategory category;
  final IconData icon;
  final Color accent;
}

const categoryVisuals = <CategoryVisual>[
  CategoryVisual(
    WardCategory.morning,
    Icons.wb_sunny_rounded,
    Color(0xFFD49A3A),
  ),
  CategoryVisual(
    WardCategory.evening,
    Icons.dark_mode_rounded,
    Color(0xFF6F78B8),
  ),
  CategoryVisual(WardCategory.sleep, Icons.bedtime_rounded, Color(0xFF8B6FA9)),
  CategoryVisual(WardCategory.travel, Icons.route_rounded, Color(0xFF3B8A7A)),
  CategoryVisual(
    WardCategory.daily,
    Icons.auto_awesome_rounded,
    Color(0xFFB97755),
  ),
  CategoryVisual(WardCategory.prayer, Icons.mosque_rounded, Color(0xFF3C7D6B)),
  CategoryVisual(
    WardCategory.general,
    Icons.volunteer_activism_rounded,
    Color(0xFFA76B78),
  ),
];

CategoryVisual visualFor(WardCategory category) =>
    categoryVisuals.firstWhere((item) => item.category == category);

class PageIntro extends StatelessWidget {
  const PageIntro({
    required this.title,
    required this.subtitle,
    this.trailing,
    super.key,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 12), trailing!],
      ],
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle({required this.title, this.action, super.key});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        ?action,
      ],
    );
  }
}

class DailyWardCard extends StatelessWidget {
  const DailyWardCard({
    required this.category,
    required this.progress,
    required this.completed,
    required this.total,
    required this.useArabicDigits,
    required this.onTap,
    super.key,
  });

  final WardCategory category;
  final double progress;
  final int completed;
  final int total;
  final bool useArabicDigits;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textColor = const Color(0xFFFFFCF5);
    final completedText = formatNumber(
      completed,
      arabicDigits: useArabicDigits,
    );
    final totalText = formatNumber(total, arabicDigits: useArabicDigits);
    return Semantics(
      button: true,
      label: '${category.title}، اكتمل $completedText من $totalText',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Ink(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [Color(0xFF1D554A), WardTheme.deepEmerald],
            ),
            borderRadius: BorderRadius.circular(30),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33153C35),
                blurRadius: 28,
                offset: Offset(0, 14),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: CustomPaint(
              painter: _IslamicPatternPainter(),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Icon(
                            visualFor(category).icon,
                            color: const Color(0xFFEFCA80),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            'وِردك الآن',
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(
                                  color: textColor.withValues(alpha: 0.76),
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                        Icon(Icons.arrow_back_rounded, color: textColor),
                      ],
                    ),
                    const SizedBox(height: 28),
                    Text(
                      category.title,
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            color: textColor,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      category.subtitle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: textColor.withValues(alpha: 0.78),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        color: const Color(0xFFEFCA80),
                        backgroundColor: Colors.white.withValues(alpha: 0.14),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '$completedText من $totalText أذكار مكتملة',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: textColor.withValues(alpha: 0.82),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CategoryTile extends StatelessWidget {
  const CategoryTile({
    required this.visual,
    required this.items,
    required this.controller,
    required this.onTap,
    this.compact = false,
    super.key,
  });

  final CategoryVisual visual;
  final List<Dhikr> items;
  final AppController controller;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final completed = controller.completedCount(items);
    final progress = controller.completionFor(items);
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: EdgeInsets.all(compact ? 16 : 18),
          child: compact
              ? Row(
                  children: [
                    _CategoryIcon(visual: visual),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _CategoryText(visual: visual, items: items),
                    ),
                    _MiniProgress(value: progress, color: visual.accent),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 16,
                      color: scheme.onSurfaceVariant,
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _CategoryIcon(visual: visual),
                        const Spacer(),
                        _MiniProgress(value: progress, color: visual.accent),
                      ],
                    ),
                    const Spacer(),
                    _CategoryText(visual: visual, items: items),
                    const SizedBox(height: 12),
                    Text(
                      '${formatNumber(completed, arabicDigits: controller.useArabicDigits)} مكتمل',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _CategoryText extends StatelessWidget {
  const _CategoryText({required this.visual, required this.items});

  final CategoryVisual visual;
  final List<Dhikr> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          visual.category.title,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          '${items.length} ذكرًا ودعاءً',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _CategoryIcon extends StatelessWidget {
  const _CategoryIcon({required this.visual});

  final CategoryVisual visual;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: visual.accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(visual.icon, color: visual.accent),
    );
  }
}

class _MiniProgress extends StatelessWidget {
  const _MiniProgress({required this.value, required this.color});

  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 38,
      height: 38,
      child: CircularProgressIndicator(
        value: value,
        strokeWidth: 3,
        color: color,
        backgroundColor: color.withValues(alpha: 0.12),
      ),
    );
  }
}

class DhikrCard extends StatelessWidget {
  const DhikrCard({
    required this.item,
    required this.controller,
    required this.onStart,
    this.showFullText = true,
    super.key,
  });

  final Dhikr item;
  final AppController controller;
  final VoidCallback onStart;
  final bool showFullText;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final count = controller.countFor(item);
    final complete = controller.isCompleted(item);
    final countText = formatNumber(
      count,
      arabicDigits: controller.useArabicDigits,
    );
    final targetText = formatNumber(
      item.target,
      arabicDigits: controller.useArabicDigits,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    item.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: controller.isFavorite(item)
                      ? 'إزالة من المفضلة'
                      : 'إضافة إلى المفضلة',
                  onPressed: () => controller.toggleFavorite(item),
                  icon: Icon(
                    controller.isFavorite(item)
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: controller.isFavorite(item) ? scheme.error : null,
                  ),
                ),
              ],
            ),
            if (item.instruction case final instruction?) ...[
              Container(
                margin: const EdgeInsets.only(top: 8, bottom: 14),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  instruction,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSecondaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
            Text(
              item.text,
              maxLines: showFullText ? null : 5,
              overflow: showFullText ? null : TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontFamily: 'Amiri',
                fontSize: 24,
                height: 1.85,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              item.source,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: controller.repetitionProgress(item),
                minHeight: 6,
                color: complete ? scheme.secondary : scheme.primary,
                backgroundColor: scheme.outlineVariant,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: complete
                        ? scheme.secondaryContainer
                        : scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    complete ? 'تمّ' : '$countText / $targetText',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: complete
                          ? scheme.onSecondaryContainer
                          : scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'نسخ',
                  onPressed: () => copyDhikr(context, item),
                  icon: const Icon(Icons.copy_rounded),
                ),
                IconButton(
                  tooltip: 'مشاركة',
                  onPressed: () => shareDhikr(context, item),
                  icon: const Icon(Icons.ios_share_rounded),
                ),
                const SizedBox(width: 4),
                FilledButton.tonalIcon(
                  onPressed: onStart,
                  icon: const Icon(Icons.touch_app_rounded),
                  label: const Text('ابدأ'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class EmptyWardState extends StatelessWidget {
  const EmptyWardState({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 82,
              height: 82,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 38, color: scheme.onPrimaryContainer),
            ),
            const SizedBox(height: 22),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (action != null) ...[const SizedBox(height: 22), action!],
          ],
        ),
      ),
    );
  }
}

Future<void> copyDhikr(BuildContext context, Dhikr item) async {
  await Clipboard.setData(ClipboardData(text: _shareText(item)));
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(const SnackBar(content: Text('تم نسخ الذكر')));
}

Future<void> shareDhikr(BuildContext context, Dhikr item) async {
  final box = context.findRenderObject() as RenderBox?;
  await SharePlus.instance.share(
    ShareParams(
      text: _shareText(item),
      subject: item.title,
      sharePositionOrigin: box == null
          ? null
          : box.localToGlobal(Offset.zero) & box.size,
    ),
  );
}

String _shareText(Dhikr item) =>
    '${item.title}\n\n${item.text}\n\n${item.source}\n\n— تطبيق وِرد';

class _IslamicPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.055)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    const step = 52.0;
    for (double x = -step; x < size.width + step; x += step) {
      for (double y = -step; y < size.height + step; y += step) {
        final rect = Rect.fromCenter(
          center: Offset(x, y),
          width: step,
          height: step,
        );
        canvas.drawArc(rect, 0, 3.14159, false, paint);
        canvas.drawArc(
          rect.shift(const Offset(step / 2, step / 2)),
          3.14159,
          3.14159,
          false,
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
