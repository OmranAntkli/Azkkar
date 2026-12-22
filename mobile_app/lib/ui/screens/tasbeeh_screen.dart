import 'package:flutter/material.dart';

import '../../core/arabic_utils.dart';
import '../../state/app_controller.dart';

class TasbeehScreen extends StatefulWidget {
  const TasbeehScreen({required this.controller, super.key});

  final AppController controller;

  @override
  State<TasbeehScreen> createState() => _TasbeehScreenState();
}

class _TasbeehScreenState extends State<TasbeehScreen> {
  static const _phrases = <String>[
    'سبحان الله',
    'الحمد لله',
    'الله أكبر',
    'لا إله إلا الله',
    'أستغفر الله',
  ];

  Future<void> _choosePhrase() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('اختر الذكر', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            for (final phrase in _phrases)
              ListTile(
                minTileHeight: 56,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                leading: Icon(
                  phrase == widget.controller.tasbeehPhrase
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                ),
                title: Text(phrase),
                onTap: () => Navigator.of(context).pop(phrase),
              ),
          ],
        ),
      ),
    );
    if (selected != null) widget.controller.setTasbeehPhrase(selected);
  }

  Future<void> _confirmReset() async {
    if (widget.controller.tasbeehCount == 0) return;
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تصفير المسبحة؟'),
        content: const Text('سيعود العدّاد الحالي إلى الصفر.'),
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
    if (accepted == true) widget.controller.resetTasbeeh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('المسبحة'),
        actions: [
          IconButton(
            tooltip: 'تصفير العدّاد',
            onPressed: _confirmReset,
            icon: const Icon(Icons.restart_alt_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        top: false,
        child: AnimatedBuilder(
          animation: widget.controller,
          builder: (context, _) {
            final scheme = Theme.of(context).colorScheme;
            final goal = widget.controller.tasbeehGoal;
            final count = widget.controller.tasbeehCount;
            final progress = goal == 0
                ? 0.0
                : (count / goal).clamp(0, 1).toDouble();
            final goalReached = goal > 0 && count >= goal;

            return LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxHeight < 650;
                final buttonSize = (constraints.maxWidth * 0.56).clamp(
                  170.0,
                  compact ? 205.0 : 238.0,
                );

                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: (constraints.maxHeight - 36).clamp(
                        0,
                        double.infinity,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Column(
                          children: [
                            Card(
                              child: ListTile(
                                minTileHeight: 74,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 5,
                                ),
                                leading: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: scheme.secondaryContainer,
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    Icons.auto_awesome_rounded,
                                    color: scheme.onSecondaryContainer,
                                  ),
                                ),
                                title: Text(widget.controller.tasbeehPhrase),
                                subtitle: const Text('اضغط لتغيير الذكر'),
                                trailing: const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                ),
                                onTap: _choosePhrase,
                              ),
                            ),
                            SizedBox(height: compact ? 18 : 32),
                            Semantics(
                              button: true,
                              label: 'عداد المسبحة، العدد $count',
                              hint: 'اضغط لزيادة العدّاد',
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: widget.controller.incrementTasbeeh,
                                child: SizedBox.square(
                                  dimension: buttonSize,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      SizedBox.expand(
                                        child: CircularProgressIndicator(
                                          value: goal == 0 ? null : progress,
                                          strokeWidth: 7,
                                          backgroundColor:
                                              scheme.primaryContainer,
                                          color: goalReached
                                              ? scheme.secondary
                                              : scheme.primary,
                                          strokeCap: StrokeCap.round,
                                        ),
                                      ),
                                      AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 180,
                                        ),
                                        margin: const EdgeInsets.all(15),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: LinearGradient(
                                            begin: Alignment.topRight,
                                            end: Alignment.bottomLeft,
                                            colors: goalReached
                                                ? [
                                                    scheme.secondary,
                                                    scheme.secondary.withValues(
                                                      alpha: 0.78,
                                                    ),
                                                  ]
                                                : [
                                                    scheme.primary,
                                                    scheme.primary.withValues(
                                                      alpha: 0.78,
                                                    ),
                                                  ],
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color:
                                                  (goalReached
                                                          ? scheme.secondary
                                                          : scheme.primary)
                                                      .withValues(alpha: 0.28),
                                              blurRadius: 30,
                                              offset: const Offset(0, 12),
                                            ),
                                          ],
                                        ),
                                        alignment: Alignment.center,
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            AnimatedSwitcher(
                                              duration: const Duration(
                                                milliseconds: 140,
                                              ),
                                              transitionBuilder:
                                                  (child, animation) =>
                                                      ScaleTransition(
                                                        scale: animation,
                                                        child: child,
                                                      ),
                                              child: Text(
                                                formatNumber(
                                                  count,
                                                  arabicDigits: widget
                                                      .controller
                                                      .useArabicDigits,
                                                ),
                                                key: ValueKey(count),
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .displayMedium
                                                    ?.copyWith(
                                                      color: goalReached
                                                          ? scheme.onSecondary
                                                          : scheme.onPrimary,
                                                      fontWeight:
                                                          FontWeight.w900,
                                                    ),
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              goalReached
                                                  ? 'أحسنت، تابع إن شئت'
                                                  : 'اضغط للعدّ',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelMedium
                                                  ?.copyWith(
                                                    color: goalReached
                                                        ? scheme.onSecondary
                                                        : scheme.onPrimary,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: compact ? 18 : 30),
                            Text(
                              goal == 0
                                  ? 'ذكر بلا عدد محدد'
                                  : '${formatNumber(count, arabicDigits: widget.controller.useArabicDigits)} من ${formatNumber(goal, arabicDigits: widget.controller.useArabicDigits)}',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                        Padding(
                          padding: EdgeInsets.only(top: compact ? 18 : 34),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'الهدف',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 10),
                              SegmentedButton<int>(
                                segments: const [
                                  ButtonSegment(
                                    value: 0,
                                    icon: Icon(Icons.all_inclusive_rounded),
                                    label: Text('حر'),
                                  ),
                                  ButtonSegment(value: 33, label: Text('٣٣')),
                                  ButtonSegment(value: 100, label: Text('١٠٠')),
                                ],
                                selected: {goal},
                                showSelectedIcon: false,
                                onSelectionChanged: (values) {
                                  widget.controller.setTasbeehGoal(
                                    values.first,
                                  );
                                },
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'يُحفظ العدّاد تلقائيًا لتكمل من حيث توقفت.',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
