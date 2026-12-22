import 'package:flutter/material.dart';

import '../../core/arabic_utils.dart';
import '../../models/dhikr.dart';
import '../../state/app_controller.dart';
import '../widgets/ward_widgets.dart';

class SessionScreen extends StatefulWidget {
  const SessionScreen({
    required this.items,
    required this.controller,
    this.initialIndex = 0,
    this.title = 'جلسة الذكر',
    super.key,
  });

  final List<Dhikr> items;
  final AppController controller;
  final int initialIndex;
  final String title;

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, widget.items.length - 1);
  }

  Dhikr get _item => widget.items[_index];

  void _move(int offset) {
    final next = (_index + offset).clamp(0, widget.items.length - 1);
    if (next == _index) return;
    setState(() => _index = next);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final count = widget.controller.countFor(_item);
    final complete = widget.controller.isCompleted(_item);
    final indexText = formatNumber(
      _index + 1,
      arabicDigits: widget.controller.useArabicDigits,
    );
    final lengthText = formatNumber(
      widget.items.length,
      arabicDigits: widget.controller.useArabicDigits,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            tooltip: widget.controller.isFavorite(_item)
                ? 'إزالة من المفضلة'
                : 'إضافة إلى المفضلة',
            onPressed: () => widget.controller.toggleFavorite(_item),
            icon: Icon(
              widget.controller.isFavorite(_item)
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: widget.controller.isFavorite(_item) ? scheme.error : null,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Row(
                children: [
                  Text(
                    '$indexText من $lengthText',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: (_index + 1) / widget.items.length,
                        minHeight: 7,
                        backgroundColor: scheme.outlineVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.04, 0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: SingleChildScrollView(
                  key: ValueKey(_item.id),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _item.title,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      if (_item.instruction case final instruction?) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: scheme.secondaryContainer.withValues(
                              alpha: 0.6,
                            ),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            instruction,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: scheme.onSecondaryContainer,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      SelectableText(
                        _item.text,
                        textAlign: TextAlign.justify,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontFamily: 'Amiri',
                          fontSize: 27,
                          height: 1.9,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHighest.withValues(
                            alpha: 0.55,
                          ),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.menu_book_rounded,
                              size: 20,
                              color: scheme.secondary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _item.source,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextButton.icon(
                            onPressed: () => copyDhikr(context, _item),
                            icon: const Icon(Icons.copy_rounded),
                            label: const Text('نسخ'),
                          ),
                          const SizedBox(width: 8),
                          TextButton.icon(
                            onPressed: () => shareDhikr(context, _item),
                            icon: const Icon(Icons.ios_share_rounded),
                            label: const Text('مشاركة'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
              decoration: BoxDecoration(
                color: scheme.surface,
                border: Border(top: BorderSide(color: scheme.outlineVariant)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton.filledTonal(
                        tooltip: 'السابق',
                        onPressed: _index > 0 ? () => _move(-1) : null,
                        icon: const Icon(Icons.arrow_forward_rounded),
                      ),
                      const SizedBox(width: 18),
                      Semantics(
                        button: true,
                        label:
                            'التكرار ${formatNumber(count, arabicDigits: widget.controller.useArabicDigits)} من ${formatNumber(_item.target, arabicDigits: widget.controller.useArabicDigits)}',
                        child: GestureDetector(
                          onTap: complete
                              ? null
                              : () => widget.controller.increment(_item),
                          onLongPress: count > 0
                              ? () => widget.controller.resetDhikr(_item)
                              : null,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 104,
                            height: 104,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: complete
                                  ? scheme.secondary
                                  : scheme.primary,
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      (complete
                                              ? scheme.secondary
                                              : scheme.primary)
                                          .withValues(alpha: 0.28),
                                  blurRadius: 24,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 160),
                              child: complete
                                  ? Icon(
                                      Icons.check_rounded,
                                      key: const ValueKey('done'),
                                      size: 42,
                                      color: scheme.onSecondary,
                                    )
                                  : Text(
                                      formatNumber(
                                        count,
                                        arabicDigits:
                                            widget.controller.useArabicDigits,
                                      ),
                                      key: ValueKey(count),
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineMedium
                                          ?.copyWith(
                                            color: scheme.onPrimary,
                                            fontWeight: FontWeight.w900,
                                          ),
                                    ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 18),
                      IconButton.filledTonal(
                        tooltip: _index < widget.items.length - 1
                            ? 'التالي'
                            : 'إنهاء',
                        onPressed: () {
                          if (_index < widget.items.length - 1) {
                            _move(1);
                          } else {
                            Navigator.of(context).pop();
                          }
                        },
                        icon: Icon(
                          _index < widget.items.length - 1
                              ? Icons.arrow_back_rounded
                              : Icons.flag_rounded,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    complete
                        ? 'أحسنت، اكتمل هذا الذكر'
                        : 'اضغط للعدّ • ضغطة مطوّلة للتصفير',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
