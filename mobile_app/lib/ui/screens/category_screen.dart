import 'package:flutter/material.dart';

import '../../core/arabic_utils.dart';
import '../../models/dhikr.dart';
import '../../state/app_controller.dart';
import '../widgets/ward_widgets.dart';
import 'session_screen.dart';

class CategoryScreen extends StatelessWidget {
  const CategoryScreen({
    required this.category,
    required this.controller,
    super.key,
  });

  final WardCategory category;
  final AppController controller;

  void _openSession(BuildContext context, List<Dhikr> items, [int? index]) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SessionScreen(
          items: items,
          controller: controller,
          initialIndex: index ?? _firstIncomplete(items),
          title: category.title,
        ),
      ),
    );
  }

  int _firstIncomplete(List<Dhikr> items) {
    final index = items.indexWhere((item) => !controller.isCompleted(item));
    return index < 0 ? 0 : index;
  }

  @override
  Widget build(BuildContext context) {
    final items = controller.itemsFor(category);
    final completed = controller.completedCount(items);
    final progress = controller.completionFor(items);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(category.title)),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        itemCount: items.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        visualFor(category).icon,
                        color: scheme.onPrimaryContainer,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          category.subtitle,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(color: scheme.onPrimaryContainer),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      color: scheme.primary,
                      backgroundColor: scheme.onPrimaryContainer.withValues(
                        alpha: 0.12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${formatNumber(completed, arabicDigits: controller.useArabicDigits)} من ${formatNumber(items.length, arabicDigits: controller.useArabicDigits)} مكتمل',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            );
          }
          final itemIndex = index - 1;
          return DhikrCard(
            item: items[itemIndex],
            controller: controller,
            onStart: () => _openSession(context, items, itemIndex),
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
          child: FilledButton.icon(
            onPressed: () => _openSession(context, items),
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(
              progress > 0 && progress < 1 ? 'تابع الورد' : 'ابدأ الورد',
            ),
          ),
        ),
      ),
    );
  }
}
