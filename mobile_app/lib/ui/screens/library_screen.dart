import 'package:flutter/material.dart';

import '../../core/arabic_utils.dart';
import '../../models/dhikr.dart';
import '../../state/app_controller.dart';
import '../widgets/ward_widgets.dart';
import 'category_screen.dart';
import 'session_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({required this.controller, super.key});

  final AppController controller;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final _searchController = TextEditingController();
  WardCategory? _selectedCategory;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openCategory(WardCategory category) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            CategoryScreen(category: category, controller: widget.controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text;
    final searching = normalizeArabic(query).isNotEmpty;
    final results = widget.controller.search(
      query,
      category: _selectedCategory,
    );
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 110),
        children: [
          const PageIntro(
            title: 'مكتبة الأذكار',
            subtitle: 'ابحث بالكلمة أو اختر الباب المناسب لك.',
          ),
          const SizedBox(height: 22),
          TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'ابحث عن ذكر أو دعاء…',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: searching
                  ? IconButton(
                      tooltip: 'مسح البحث',
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.close_rounded),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: WardCategory.values.length + 1,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = index == 0
                    ? null
                    : WardCategory.values[index - 1];
                return FilterChip(
                  selected: _selectedCategory == category,
                  label: Text(category?.title ?? 'الكل'),
                  onSelected: (_) =>
                      setState(() => _selectedCategory = category),
                );
              },
            ),
          ),
          const SizedBox(height: 26),
          if (!searching && _selectedCategory == null) ...[
            const SectionTitle(title: 'الأبواب'),
            const SizedBox(height: 14),
            for (final visual in categoryVisuals) ...[
              CategoryTile(
                visual: visual,
                items: widget.controller.itemsFor(visual.category),
                controller: widget.controller,
                compact: true,
                onTap: () => _openCategory(visual.category),
              ),
              const SizedBox(height: 12),
            ],
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    'النتائج',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Text(
                  '${formatNumber(results.length, arabicDigits: widget.controller.useArabicDigits)} نتيجة',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (results.isEmpty)
              const EmptyWardState(
                icon: Icons.search_off_rounded,
                title: 'لم نعثر على نتيجة',
                message: 'جرّب كلمة أبسط أو اختر تصنيفًا آخر.',
              )
            else
              for (var index = 0; index < results.length; index++) ...[
                DhikrCard(
                  item: results[index],
                  controller: widget.controller,
                  showFullText: false,
                  onStart: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => SessionScreen(
                          items: results,
                          controller: widget.controller,
                          initialIndex: index,
                          title: 'نتائج البحث',
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),
              ],
          ],
        ],
      ),
    );
  }
}
