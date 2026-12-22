import 'package:flutter/material.dart';

import '../../state/app_controller.dart';
import '../widgets/ward_widgets.dart';
import 'session_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({required this.controller, super.key});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final items = controller.favoriteItems;
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 110),
        children: [
          PageIntro(
            title: 'المفضلة',
            subtitle: 'أذكارك المحفوظة قريبة منك دائمًا.',
            trailing: items.isEmpty
                ? null
                : IconButton.filled(
                    tooltip: 'بدء جلسة المفضلة',
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => SessionScreen(
                            items: items,
                            controller: controller,
                            title: 'المفضلة',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.play_arrow_rounded),
                  ),
          ),
          const SizedBox(height: 24),
          if (items.isEmpty)
            const EmptyWardState(
              icon: Icons.favorite_border_rounded,
              title: 'لا توجد أذكار محفوظة بعد',
              message: 'اضغط رمز القلب بجانب أي ذكر ليظهر هنا.',
            )
          else
            for (var index = 0; index < items.length; index++) ...[
              DhikrCard(
                item: items[index],
                controller: controller,
                showFullText: false,
                onStart: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SessionScreen(
                        items: items,
                        controller: controller,
                        initialIndex: index,
                        title: 'المفضلة',
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),
            ],
        ],
      ),
    );
  }
}
