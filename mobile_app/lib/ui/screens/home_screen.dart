import 'package:flutter/material.dart';

import '../../core/arabic_utils.dart';
import '../../core/ward_theme.dart';
import '../../models/dhikr.dart';
import '../../state/app_controller.dart';
import '../widgets/ward_widgets.dart';
import 'category_screen.dart';
import 'session_screen.dart';
import 'tasbeeh_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    required this.controller,
    required this.onBrowse,
    super.key,
  });

  final AppController controller;
  final VoidCallback onBrowse;

  WardCategory get _currentCategory {
    final hour = controller.currentTime.hour;
    return hour >= 4 && hour < 16 ? WardCategory.morning : WardCategory.evening;
  }

  void _openCategory(BuildContext context, WardCategory category) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            CategoryScreen(category: category, controller: controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final category = _currentCategory;
    final wardItems = controller.itemsFor(category);
    final featured = controller.featuredDhikr;
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 110),
            sliver: SliverList.list(
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: scheme.primary,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'و',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              fontFamily: 'Amiri',
                              color: scheme.onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'وِرد',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Text(
                            'رفيقك للذكر كل يوم',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'تبديل المظهر',
                      onPressed: () {
                        final next = switch (controller.themePreference) {
                          WardThemePreference.system =>
                            WardThemePreference.light,
                          WardThemePreference.light => WardThemePreference.dark,
                          WardThemePreference.dark =>
                            WardThemePreference.system,
                        };
                        controller.setThemePreference(next);
                      },
                      icon: Icon(
                        controller.themePreference == WardThemePreference.dark
                            ? Icons.light_mode_rounded
                            : Icons.dark_mode_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                Text(
                  greetingFor(controller.currentTime),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'لحظات قليلة تصنع يومًا أكثر سكينة.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                DailyWardCard(
                  category: category,
                  progress: controller.completionFor(wardItems),
                  completed: controller.completedCount(wardItems),
                  total: wardItems.length,
                  useArabicDigits: controller.useArabicDigits,
                  onTap: () => _openCategory(context, category),
                ),
                const SizedBox(height: 30),
                const SectionTitle(title: 'لحظة ذكر'),
                const SizedBox(height: 14),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cards = [
                      _MomentFeatureCard(
                        icon: Icons.auto_stories_rounded,
                        eyebrow: 'ورد خفيف حين يضيق الوقت',
                        title: 'ورد ٥ دقائق',
                        action: 'ابدأ الآن',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => SessionScreen(
                                items: controller.quickWardItems,
                                controller: controller,
                                title: 'ورد ٥ دقائق',
                              ),
                            ),
                          );
                        },
                      ),
                      _MomentFeatureCard(
                        icon: Icons.touch_app_rounded,
                        eyebrow: controller.tasbeehCount == 0
                            ? 'ذكر بلا عدد'
                            : 'تابع من ${formatNumber(controller.tasbeehCount, arabicDigits: controller.useArabicDigits)}',
                        title: 'المسبحة',
                        action: 'افتح المسبحة',
                        accent: true,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  TasbeehScreen(controller: controller),
                            ),
                          );
                        },
                      ),
                    ];
                    if (constraints.maxWidth < 340) {
                      return Column(
                        children: [
                          cards.first,
                          const SizedBox(height: 12),
                          cards.last,
                        ],
                      );
                    }
                    return IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: cards.first),
                          const SizedBox(width: 12),
                          Expanded(child: cards.last),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 26),
                Row(
                  children: [
                    Expanded(
                      child: _StatPill(
                        value: formatNumber(
                          controller.items.length,
                          arabicDigits: controller.useArabicDigits,
                        ),
                        label: 'ذكرًا ودعاءً',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatPill(
                        value: formatNumber(
                          WardCategory.values.length,
                          arabicDigits: controller.useArabicDigits,
                        ),
                        label: 'أبواب متنوعة',
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: _StatPill(value: '✓', label: 'يعمل دون نت'),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                SectionTitle(
                  title: 'ابدأ من هنا',
                  action: TextButton(
                    onPressed: onBrowse,
                    child: const Text('عرض الكل'),
                  ),
                ),
                const SizedBox(height: 14),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 680 ? 4 : 2;
                    final textScale = MediaQuery.textScalerOf(context).scale(1);
                    final cardExtent = columns == 2
                        ? 206 + ((textScale - 1) * 76).clamp(0, 76)
                        : 188 + ((textScale - 1) * 64).clamp(0, 64);
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 4,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        mainAxisExtent: cardExtent.toDouble(),
                      ),
                      itemBuilder: (context, index) {
                        final visual = categoryVisuals[index];
                        final items = controller.itemsFor(visual.category);
                        return CategoryTile(
                          visual: visual,
                          items: items,
                          controller: controller,
                          onTap: () => _openCategory(context, visual.category),
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: 32),
                const SectionTitle(title: 'ذكر اليوم'),
                const SizedBox(height: 14),
                DhikrCard(
                  item: featured,
                  controller: controller,
                  showFullText: false,
                  onStart: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => SessionScreen(
                          items: [featured],
                          controller: controller,
                          title: 'ذكر اليوم',
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MomentFeatureCard extends StatelessWidget {
  const _MomentFeatureCard({
    required this.icon,
    required this.eyebrow,
    required this.title,
    required this.action,
    required this.onTap,
    this.accent = false,
  });

  final IconData icon;
  final String eyebrow;
  final String title;
  final String action;
  final VoidCallback onTap;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final background = accent
        ? scheme.secondaryContainer
        : scheme.primaryContainer;
    final foreground = accent
        ? scheme.onSecondaryContainer
        : scheme.onPrimaryContainer;
    return Semantics(
      button: true,
      label: '$title، $eyebrow',
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: foreground.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon, color: foreground),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  eyebrow,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: foreground.withValues(alpha: 0.78),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        action,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: foreground,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    Icon(Icons.arrow_back_rounded, size: 20, color: foreground),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
