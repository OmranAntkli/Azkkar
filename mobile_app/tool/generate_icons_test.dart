import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('generate Ward launcher icons', () async {
    final androidTargets = <String, int>{
      'android/app/src/main/res/mipmap-mdpi/ic_launcher.png': 48,
      'android/app/src/main/res/mipmap-hdpi/ic_launcher.png': 72,
      'android/app/src/main/res/mipmap-xhdpi/ic_launcher.png': 96,
      'android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png': 144,
      'android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png': 192,
    };

    for (final target in androidTargets.entries) {
      await _writeIcon(target.key, target.value);
    }

    const iosDirectory = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
    final contents =
        jsonDecode(await File('$iosDirectory/Contents.json').readAsString())
            as Map<String, dynamic>;
    final images = contents['images'] as List<dynamic>;
    for (final rawImage in images) {
      final image = rawImage as Map<String, dynamic>;
      final filename = image['filename'];
      final sizeValue = image['size'];
      final scaleValue = image['scale'];
      if (filename is! String ||
          sizeValue is! String ||
          scaleValue is! String) {
        continue;
      }
      final logicalSize = double.parse(sizeValue.split('x').first);
      final scale = double.parse(scaleValue.replaceAll('x', ''));
      await _writeIcon(
        '$iosDirectory/$filename',
        (logicalSize * scale).round(),
      );
    }

    await _writeIcon('assets/icon/ward_icon_1024.png', 1024);
  });
}

Future<void> _writeIcon(String path, int size) async {
  final file = File(path);
  await file.parent.create(recursive: true);
  await file.writeAsBytes(await _renderIcon(size), flush: true);
}

Future<Uint8List> _renderIcon(int size) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  final scale = size / 1024;
  canvas.scale(scale, scale);

  final background = ui.Paint()
    ..shader = ui.Gradient.linear(
      const ui.Offset(1024, 0),
      const ui.Offset(0, 1024),
      const [ui.Color(0xFF1D6255), ui.Color(0xFF082B25)],
    );
  canvas.drawRect(const ui.Rect.fromLTWH(0, 0, 1024, 1024), background);

  final pattern = ui.Paint()
    ..color = const ui.Color(0x19F3D18A)
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 8;
  for (var offset = -128.0; offset < 1152; offset += 180) {
    canvas.drawCircle(ui.Offset(offset, 880), 220, pattern);
    canvas.drawCircle(ui.Offset(offset + 90, 970), 220, pattern);
  }

  final crescentOuter = ui.Path()
    ..addOval(
      ui.Rect.fromCircle(center: const ui.Offset(478, 522), radius: 286),
    );
  final crescentCutout = ui.Path()
    ..addOval(
      ui.Rect.fromCircle(center: const ui.Offset(602, 430), radius: 258),
    );
  final crescent = ui.Path.combine(
    ui.PathOperation.difference,
    crescentOuter,
    crescentCutout,
  );
  canvas.drawPath(
    crescent,
    ui.Paint()
      ..color = const ui.Color(0xFFF5E9CC)
      ..style = ui.PaintingStyle.fill,
  );

  final star = ui.Path();
  const center = ui.Offset(715, 292);
  for (var index = 0; index < 16; index++) {
    final radius = index.isEven ? 84.0 : 34.0;
    final angle = -math.pi / 2 + index * math.pi / 8;
    final point = ui.Offset(
      center.dx + math.cos(angle) * radius,
      center.dy + math.sin(angle) * radius,
    );
    if (index == 0) {
      star.moveTo(point.dx, point.dy);
    } else {
      star.lineTo(point.dx, point.dy);
    }
  }
  star.close();
  canvas.drawPath(
    star,
    ui.Paint()
      ..color = const ui.Color(0xFFE3B764)
      ..style = ui.PaintingStyle.fill,
  );

  canvas.drawCircle(
    const ui.Offset(755, 470),
    18,
    ui.Paint()..color = const ui.Color(0xFFE3B764),
  );

  final picture = recorder.endRecording();
  final image = await picture.toImage(size, size);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  if (data == null) throw StateError('Unable to encode launcher icon.');
  return data.buffer.asUint8List();
}
