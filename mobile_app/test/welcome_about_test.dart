import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ward_app/app.dart';
import 'package:ward_app/core/ward_theme.dart';
import 'package:ward_app/state/app_controller.dart';
import 'package:ward_app/ui/screens/about_screen.dart';
import 'package:ward_app/ui/screens/welcome_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  void useMobileViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('welcome screen is shown once and opens the app', (tester) async {
    useMobileViewport(tester);
    late AppController controller;
    await tester.runAsync(() async {
      controller = await AppController.preview(hasSeenWelcome: false);
    });

    await tester.pumpWidget(WardApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.text('ابدأ رحلتك'), findsOneWidget);
    await expectLater(
      find.byType(WelcomeScreen),
      matchesGoldenFile('goldens/welcome_mobile.png'),
    );

    await tester.tap(find.byKey(const ValueKey('welcome-start-button')));
    await tester.pumpAndSettle();

    expect(controller.hasSeenWelcome, isTrue);
    expect(find.text('وِردك الآن'), findsOneWidget);
  });

  testWidgets('about screen presents the developer and project mission', (
    tester,
  ) async {
    useMobileViewport(tester);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: WardTheme.light(),
        home: const Directionality(
          textDirection: TextDirection.rtl,
          child: AboutScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('المهندس عمران أحمد الانطكلي'), findsOneWidget);
    expect(find.textContaining('التحول الرقمي'), findsWidgets);
    await expectLater(
      find.byType(AboutScreen),
      matchesGoldenFile('goldens/about_mobile.png'),
    );
    await tester.scrollUntilVisible(find.text('خصوصيتك'), 300);
    expect(find.text('خصوصيتك'), findsOneWidget);
  });
}
