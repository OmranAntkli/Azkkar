import 'package:flutter_test/flutter_test.dart';
import 'package:ward_app/state/app_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('quick ward uses the five reviewed complete adhkar', () async {
    final controller = await AppController.preview();

    expect(controller.quickWardItems.map((item) => item.id), [
      'me-05',
      'me-06',
      'me-07',
      'g-01',
      'g-02',
    ]);
    expect(
      controller.quickWardItems.fold<int>(0, (sum, item) => sum + item.target),
      9,
    );
  });

  test('tasbeeh counter and goals update predictably', () async {
    final controller = await AppController.preview();

    controller.incrementTasbeeh();
    controller.incrementTasbeeh();
    expect(controller.tasbeehCount, 2);

    controller.setTasbeehGoal(100);
    expect(controller.tasbeehGoal, 100);

    controller.setTasbeehPhrase('الحمد لله');
    expect(controller.tasbeehPhrase, 'الحمد لله');
    expect(controller.tasbeehCount, 0);
  });
}
