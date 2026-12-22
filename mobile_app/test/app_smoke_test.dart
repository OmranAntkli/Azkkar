import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ward_app/app.dart';
import 'package:ward_app/state/app_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('home screen renders correctly on a mobile viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    late AppController controller;
    await tester.runAsync(() async {
      controller = await AppController.preview();
    });

    await tester.pumpWidget(WardApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('وِرد'), findsOneWidget);
    expect(find.text('وِردك الآن'), findsOneWidget);
    expect(find.text('ورد ٥ دقائق'), findsOneWidget);
    expect(find.text('المسبحة'), findsOneWidget);
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.byIcon(Icons.home_rounded), findsOneWidget);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/home_mobile.png'),
    );
  });
}
