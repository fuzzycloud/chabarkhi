// Explicit development tool: flutter test tool/generate_brand_assets_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:chabarkhi/widgets/paper_mark.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('render brand assets at their native sizes', () async {
    Future<void> render(
      String file,
      int pixels, {
      bool transparent = false,
    }) async {
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      canvas.drawColor(
        transparent ? const ui.Color(0x00000000) : const ui.Color(0xFFEDF3EA),
        ui.BlendMode.src,
      );
      canvas.translate(pixels * .2, pixels * .2);
      PaperMarkPainter(const ui.Color(0xFF365C49))
          .paint(canvas, ui.Size.square(pixels * .6));
      final picture = recorder.endRecording();
      final image = await picture.toImage(pixels, pixels);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await File(file).writeAsBytes(bytes!.buffer.asUint8List());
      image.dispose();
      picture.dispose();
    }

    for (final entry in {
      'mdpi': 48,
      'hdpi': 72,
      'xhdpi': 96,
      'xxhdpi': 144,
      'xxxhdpi': 192,
    }.entries) {
      await render(
        'android/app/src/main/res/mipmap-${entry.key}/ic_launcher.png',
        entry.value,
      );
    }
    const iconRoot = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
    final manifest =
        jsonDecode(await File('$iconRoot/Contents.json').readAsString()) as Map;
    for (final icon in manifest['images'] as List) {
      final points = double.parse((icon['size'] as String).split('x').first);
      final scale = double.parse((icon['scale'] as String).replaceAll('x', ''));
      await render('$iconRoot/${icon['filename']}', (points * scale).round());
    }
    const launchRoot = 'ios/Runner/Assets.xcassets/LaunchImage.imageset';
    for (final scale in [1, 2, 3]) {
      await render(
        '$launchRoot/LaunchImage${scale == 1 ? '' : '@${scale}x'}.png',
        192 * scale,
        transparent: true,
      );
    }
  });
}
